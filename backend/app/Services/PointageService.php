<?php

namespace App\Services;

use App\Exceptions\ApiException;
use App\Models\Creneau;
use App\Models\Device;
use App\Models\Pointage;
use App\Models\PointageTentative;
use App\Models\Salle;
use App\Models\User;
use Illuminate\Support\Carbon;

class PointageService
{
    public function __construct(private readonly GeoService $geo) {}

    /**
     * Vérifie une tentative de pointage et renvoie le pointage retenu.
     *
     * @param  array<string, mixed>  $donnees
     *
     * @throws ApiException
     */
    public function pointer(User $etudiant, array $donnees): Pointage
    {
        $maintenant = now();
        $date = $maintenant->toDateString();
        $base = [
            'user_id' => $etudiant->id,
            'device_id' => $donnees['device_id'] ?? null,
            'latitude' => $donnees['latitude'] ?? null,
            'longitude' => $donnees['longitude'] ?? null,
            'precision_m' => $donnees['precision_m'] ?? null,
        ];

        // 1. Compte actif.
        if (! $etudiant->estActif()) {
            $this->journaliser($base, 'COMPTE_NON_ACTIF');
            throw ApiException::make('COMPTE_NON_ACTIF', 'Votre compte n\'est pas actif.', 403);
        }

        // 2. Appareil lié au compte.
        $appareil = Device::query()
            ->where('user_id', $etudiant->id)
            ->where('device_id', $donnees['device_id'])
            ->where('actif', true)
            ->first();

        if (! $appareil) {
            $this->journaliser($base, 'APPAREIL_NON_LIE');
            throw ApiException::make('APPAREIL_NON_LIE', 'Cet appareil n\'est pas lié à votre compte.', 403);
        }

        // 3. QR valide et de la salle.
        $salle = Salle::where('qr_token', $donnees['salle_qr'])->first();

        if (! $salle) {
            $this->journaliser($base, 'QR_INVALIDE');
            throw ApiException::make('QR_INVALIDE', 'Le QR de la salle n\'est pas valide.');
        }

        // 4. Créneau ouvert pour un cours de l'étudiant.
        $creneau = $this->creneauOuvert($etudiant, $salle, $maintenant);

        if (! $creneau) {
            $this->journaliser($base, 'AUCUN_CRENEAU_OUVERT');
            throw ApiException::make('AUCUN_CRENEAU_OUVERT', 'Aucun cours n\'est ouvert en ce moment.');
        }

        $base['creneau_id'] = $creneau->id;

        // 5. Pas de doublon.
        $existe = Pointage::query()
            ->where('user_id', $etudiant->id)
            ->where('creneau_id', $creneau->id)
            ->whereDate('date', $date)
            ->exists();

        if ($existe) {
            $this->journaliser($base, 'DEJA_POINTE');
            throw ApiException::make('DEJA_POINTE', 'Vous avez déjà pointé pour ce créneau.', 409);
        }

        // 6. Position non simulée.
        if (($donnees['position_simulee'] ?? false) === true) {
            $this->journaliser($base, 'POSITION_SIMULEE');
            throw ApiException::make('POSITION_SIMULEE', 'Position simulée détectée.');
        }

        // 7. Précision et distance.
        $precision = (float) $donnees['precision_m'];
        $distance = $this->geo->distanceMetres(
            (float) $donnees['latitude'],
            (float) $donnees['longitude'],
            (float) $salle->latitude,
            (float) $salle->longitude,
        );

        if ($precision > (float) config('presence.precision_limite_m')) {
            $this->journaliser($base, 'PRECISION_INSUFFISANTE');
            throw ApiException::make('PRECISION_INSUFFISANTE', 'La précision GPS est insuffisante.', 422, [
                'precision_m' => round($precision, 1),
                'limite_m' => (float) config('presence.precision_limite_m'),
            ]);
        }

        if ($distance > (float) $salle->rayon_m) {
            $this->journaliser($base, 'HORS_ZONE');
            throw ApiException::make('HORS_ZONE', 'Vous êtes trop loin de la salle.', 422, [
                'distance_m' => round($distance, 1),
                'rayon_m' => (int) $salle->rayon_m,
            ]);
        }

        $aVerifier = $precision > (float) config('presence.precision_max_m');

        // 8. Visage : la similarité est calculée ici, jamais crue sur parole.
        $vecteur = $donnees['vecteur_visage'] ?? [];
        $score = $this->geo->similariteCosinus((array) $vecteur, (array) ($etudiant->visage_vecteur ?? []));

        if ($score < (float) config('presence.seuil_visage_limite')) {
            $this->journaliser($base, 'VISAGE_NON_RECONNU');
            throw ApiException::make('VISAGE_NON_RECONNU', 'Votre visage n\'a pas été reconnu.', 422, [
                'score_visage' => round($score, 3),
            ]);
        }

        if ($score < (float) config('presence.seuil_visage')) {
            $aVerifier = true;
        }

        // 9. Vivacité, déclarée par l'app.
        if (($donnees['vivacite_ok'] ?? false) !== true) {
            $this->journaliser($base, 'VIVACITE_ECHOUEE');
            throw ApiException::make('VIVACITE_ECHOUEE', 'Le contrôle de vivacité a échoué.');
        }

        $statut = $aVerifier
            ? Pointage::STATUT_A_VERIFIER
            : $this->statutHoraire($creneau, $maintenant);

        $pointage = Pointage::create([
            'creneau_id' => $creneau->id,
            'date' => $date,
            'user_id' => $etudiant->id,
            'device_id' => $appareil->device_id,
            'latitude' => $donnees['latitude'],
            'longitude' => $donnees['longitude'],
            'precision_m' => $precision,
            'distance_m' => round($distance, 2),
            'score_visage' => round($score, 4),
            'statut' => $statut,
            'source' => Pointage::SOURCE_APP,
            'heure_arrivee' => $maintenant,
        ]);

        $this->journaliser($base, $statut);

        return $pointage;
    }

    /**
     * Créneau du jour, pour un cours de l'étudiant, dans la salle du QR.
     */
    public function creneauOuvert(User $etudiant, Salle $salle, Carbon $maintenant): ?Creneau
    {
        $coursIds = $etudiant->cours()->pluck('cours.id');

        $creneaux = Creneau::query()
            ->with('cours')
            ->whereIn('cours_id', $coursIds)
            ->where('actif', true)
            ->where('jour_semaine', $maintenant->isoWeekday())
            ->get();

        $ouvertureAvant = (int) config('presence.ouverture_avant_min');
        $heure = $maintenant->format('H:i:s');

        return $creneaux->first(function (Creneau $creneau) use ($salle, $heure, $ouvertureAvant) {
            if ((int) $creneau->cours?->salle_id !== (int) $salle->id) {
                return false;
            }

            $debut = Carbon::createFromFormat('H:i:s', $creneau->debut)->subMinutes($ouvertureAvant)->format('H:i:s');

            return $heure >= $debut && $heure <= $creneau->fin;
        });
    }

    private function statutHoraire(Creneau $creneau, Carbon $maintenant): string
    {
        $limite = Carbon::createFromFormat('H:i:s', $creneau->debut)
            ->addMinutes((int) $creneau->tolerance_retard_min)
            ->format('H:i:s');

        return $maintenant->format('H:i:s') <= $limite
            ? Pointage::STATUT_A_L_HEURE
            : Pointage::STATUT_EN_RETARD;
    }

    /**
     * @param  array<string, mixed>  $base
     */
    private function journaliser(array $base, string $resultat): void
    {
        PointageTentative::create([
            'user_id' => $base['user_id'],
            'creneau_id' => $base['creneau_id'] ?? null,
            'device_id' => $base['device_id'] ?? null,
            'latitude' => $base['latitude'] ?? null,
            'longitude' => $base['longitude'] ?? null,
            'precision_m' => $base['precision_m'] ?? null,
            'resultat' => $resultat,
            'created_at' => now(),
        ]);
    }
}
