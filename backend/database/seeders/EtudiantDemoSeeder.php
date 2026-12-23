<?php

namespace Database\Seeders;

use App\Models\Anomalie;
use App\Models\Cours;
use App\Models\Creneau;
use App\Models\Device;
use App\Models\Pointage;
use App\Models\PointageTentative;
use App\Models\Salle;
use App\Models\User;
use App\Services\GeoService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;

/**
 * Jeu de données de démonstration pour un étudiant :
 * FIODE Bel, matricule 10584925, mot de passe « aloha2026 ».
 *
 * - compte actif, visage enrôlé et appareil lié ;
 * - inscrit à 5 cours dans la salle existante ;
 * - emploi du temps complet du lundi au vendredi ;
 * - pointages sur 10 semaines : à l'heure, en retard, à vérifier, refusés,
 *   et absences (aucun pointage pour la séance).
 *
 * Le seeder est idempotent : on peut le relancer sans créer de doublons.
 * L'identifiant d'appareil lié vient de APPAREIL_DEMO_ID (par défaut celui
 * de l'application de bureau Linux).
 */
class EtudiantDemoSeeder extends Seeder
{
    private const MATRICULE = '10584925';

    private const NOM = 'FIODE Bel';

    private const EMAIL = 'fiode.bel@aloha.test';

    private const MOT_DE_PASSE = 'aloha2026';

    private const SEMAINES_DE_POINTAGES = 10;

    private const APPAREIL_DEMO_ID = 'aloha-6cd45ad5fba39763';

    /**
     * Cycle de 20 séances : 12 à l'heure, 3 en retard, 1 à vérifier,
     * 1 refusée, 3 absences.
     *
     * @var array<int, string>
     */
    private array $cycleStatuts = [
        'a_l_heure', 'a_l_heure', 'en_retard', 'a_l_heure', 'absent',
        'a_l_heure', 'a_l_heure', 'a_verifier', 'a_l_heure', 'en_retard',
        'a_l_heure', 'absent', 'a_l_heure', 'refuse', 'a_l_heure',
        'en_retard', 'a_l_heure', 'absent', 'a_l_heure', 'a_l_heure',
    ];

    /**
     * Emploi du temps hebdomadaire : jour 1 = lundi ... 7 = dimanche.
     *
     * @var array<int, array{cours: string, jour: int, debut: string, fin: string, tolerance: int}>
     */
    private array $emploiDuTemps = [
        ['cours' => 'Développement Mobile', 'jour' => 1, 'debut' => '08:00', 'fin' => '10:00', 'tolerance' => 10],
        ['cours' => 'Développement Mobile', 'jour' => 3, 'debut' => '12:00', 'fin' => '15:00', 'tolerance' => 10],
        ['cours' => 'ADB', 'jour' => 1, 'debut' => '10:00', 'fin' => '12:00', 'tolerance' => 10],
        ['cours' => 'ADB', 'jour' => 4, 'debut' => '08:00', 'fin' => '10:00', 'tolerance' => 15],
        ['cours' => 'Bases de données', 'jour' => 2, 'debut' => '08:00', 'fin' => '10:00', 'tolerance' => 10],
        ['cours' => 'Bases de données', 'jour' => 4, 'debut' => '14:00', 'fin' => '16:00', 'tolerance' => 5],
        ['cours' => 'Algorithmique', 'jour' => 2, 'debut' => '10:00', 'fin' => '12:00', 'tolerance' => 10],
        ['cours' => 'Algorithmique', 'jour' => 5, 'debut' => '08:00', 'fin' => '10:00', 'tolerance' => 10],
        ['cours' => 'Réseaux et Systèmes', 'jour' => 3, 'debut' => '08:00', 'fin' => '10:00', 'tolerance' => 10],
        ['cours' => 'Réseaux et Systèmes', 'jour' => 5, 'debut' => '14:00', 'fin' => '16:00', 'tolerance' => 10],
    ];

    public function run(): void
    {
        $enseignant = User::query()
            ->where('role', User::ROLE_ENSEIGNANT)
            ->orderBy('id')
            ->first();

        if (! $enseignant) {
            $enseignant = User::create([
                'name' => (string) env('ENSEIGNANT_NOM', 'Enseignant Aloha'),
                'email' => (string) env('ENSEIGNANT_EMAIL', 'enseignant@aloha.test'),
                'password' => (string) env('ENSEIGNANT_PASSWORD', 'password'),
                'role' => User::ROLE_ENSEIGNANT,
                'statut' => User::STATUT_ACTIF,
            ]);
        }

        $salle = Salle::query()->orderBy('id')->first();

        if (! $salle) {
            $salle = Salle::create([
                'nom' => (string) env('SALLE_NOM', 'Salle A'),
                'latitude' => (float) env('SALLE_LATITUDE', 6.3703),
                'longitude' => (float) env('SALLE_LONGITUDE', 2.3912),
                'rayon_m' => (int) env('SALLE_RAYON_M', 40),
                'qr_token' => Salle::nouveauToken(),
            ]);
        }

        $coursParIntitule = [];

        foreach (['Développement Mobile', 'ADB', 'Bases de données', 'Algorithmique', 'Réseaux et Systèmes'] as $intitule) {
            $cours = Cours::firstOrCreate(
                ['intitule' => $intitule],
                ['enseignant_id' => $enseignant->id, 'salle_id' => $salle->id],
            );

            if ((int) $cours->salle_id !== (int) $salle->id) {
                $cours->update(['salle_id' => $salle->id]);
            }

            $coursParIntitule[$intitule] = $cours;
        }

        $debut = now()->subWeeks(self::SEMAINES_DE_POINTAGES)->startOfDay();

        $etudiant = User::updateOrCreate(
            ['matricule' => self::MATRICULE],
            [
                'name' => self::NOM,
                'email' => self::EMAIL,
                'password' => self::MOT_DE_PASSE,
                'role' => User::ROLE_ETUDIANT,
                'statut' => User::STATUT_ACTIF,
                'visage_vecteur' => $this->vecteurVisageDemo(),
                'visage_enrole_le' => $debut,
                'photo_enrolement' => null,
                'visage_doublon_id' => null,
            ],
        );

        $etudiant->cours()->syncWithoutDetaching(
            array_map(fn (Cours $cours) => $cours->id, array_values($coursParIntitule)),
        );

        $creneaux = $this->poserEmploiDuTemps($coursParIntitule);

        $deviceId = (string) env('APPAREIL_DEMO_ID', self::APPAREIL_DEMO_ID);

        Device::updateOrCreate(
            ['device_id' => $deviceId],
            [
                'user_id' => $etudiant->id,
                'nom' => 'Aloha (appareil de démo)',
                'lie_le' => $debut,
                'actif' => true,
            ],
        );

        $this->genererPointages($etudiant, $salle, $deviceId, $creneaux, $debut);
    }

    /**
     * Crée ou met à jour les créneaux de l'emploi du temps, puis désactive
     * les anciens créneaux hors emploi du temps pour ces cours.
     *
     * @param  array<string, Cours>  $coursParIntitule
     * @return array<int, Creneau>
     */
    private function poserEmploiDuTemps(array $coursParIntitule): array
    {
        $creneaux = [];
        $ids = [];

        foreach ($this->emploiDuTemps as $ligne) {
            $cours = $coursParIntitule[$ligne['cours']];

            $creneau = Creneau::updateOrCreate(
                [
                    'cours_id' => $cours->id,
                    'jour_semaine' => $ligne['jour'],
                    'debut' => $ligne['debut'].':00',
                    'fin' => $ligne['fin'].':00',
                ],
                [
                    'tolerance_retard_min' => $ligne['tolerance'],
                    'actif' => true,
                ],
            );

            $creneaux[] = $creneau;
            $ids[] = $creneau->id;
        }

        Creneau::query()
            ->whereIn('cours_id', array_map(fn (Cours $cours) => $cours->id, array_values($coursParIntitule)))
            ->whereNotIn('id', $ids)
            ->update(['actif' => false]);

        return $creneaux;
    }

    /**
     * Génère les pointages des 10 dernières semaines pour chaque créneau.
     *
     * @param  array<int, Creneau>  $creneaux
     */
    private function genererPointages(
        User $etudiant,
        Salle $salle,
        string $deviceId,
        array $creneaux,
        Carbon $debut,
    ): void {
        Pointage::where('user_id', $etudiant->id)->delete();
        PointageTentative::where('user_id', $etudiant->id)->delete();
        Anomalie::where('user_id', $etudiant->id)->delete();

        $geo = app(GeoService::class);
        $aujourdHui = now()->startOfDay();
        $compteur = 0;
        $pointageAVerifier = null;

        foreach ($creneaux as $creneau) {
            $jour = $debut->copy();
            $decalage = ((int) $creneau->jour_semaine - $jour->isoWeekday() + 7) % 7;
            $jour->addDays($decalage);

            while ($jour->lte($aujourdHui)) {
                $statut = $this->cycleStatuts[$compteur % count($this->cycleStatuts)];
                $compteur++;

                $date = $jour->copy();
                $debutCreneau = Carbon::parse($date->toDateString().' '.$creneau->debut);
                $tolerance = max(1, (int) $creneau->tolerance_retard_min);

                if ($statut === 'absent') {
                    PointageTentative::create([
                        'user_id' => $etudiant->id,
                        'creneau_id' => $creneau->id,
                        'device_id' => $deviceId,
                        'latitude' => $salle->latitude,
                        'longitude' => $salle->longitude,
                        'precision_m' => 12.0,
                        'resultat' => random_int(0, 1) === 1 ? 'HORS_ZONE' : 'VISAGE_NON_RECONNU',
                        'created_at' => $debutCreneau->copy()->addMinutes(random_int(1, 20)),
                    ]);

                    $jour->addWeek();

                    continue;
                }

                $minutes = $statut === 'en_retard'
                    ? $tolerance + random_int(4, 30)
                    : random_int(0, $tolerance);

                $heureArrivee = $debutCreneau->copy()
                    ->addMinutes($minutes)
                    ->addSeconds(random_int(0, 59));

                $latitude = round((float) $salle->latitude + random_int(-7, 7) / 100000, 7);
                $longitude = round((float) $salle->longitude + random_int(-7, 7) / 100000, 7);
                $distance = $geo->distanceMetres(
                    $latitude,
                    $longitude,
                    (float) $salle->latitude,
                    (float) $salle->longitude,
                );

                $estAVerifier = $statut === 'a_verifier';
                $precision = $estAVerifier
                    ? round(random_int(230, 440) / 10, 1)
                    : round(random_int(35, 180) / 10, 1);
                $score = $estAVerifier
                    ? round(random_int(520, 590) / 1000, 3)
                    : round(random_int(780, 980) / 1000, 3);

                $pointage = Pointage::create([
                    'creneau_id' => $creneau->id,
                    'date' => $date->toDateString(),
                    'user_id' => $etudiant->id,
                    'device_id' => $deviceId,
                    'latitude' => $latitude,
                    'longitude' => $longitude,
                    'precision_m' => $precision,
                    'distance_m' => round($distance, 2),
                    'score_visage' => $score,
                    'statut' => $statut,
                    'source' => Pointage::SOURCE_APP,
                    'heure_arrivee' => $heureArrivee,
                ]);

                PointageTentative::create([
                    'user_id' => $etudiant->id,
                    'creneau_id' => $creneau->id,
                    'device_id' => $deviceId,
                    'latitude' => $latitude,
                    'longitude' => $longitude,
                    'precision_m' => $precision,
                    'resultat' => $statut,
                    'created_at' => $heureArrivee,
                ]);

                if ($estAVerifier) {
                    $pointageAVerifier = $pointage;
                }

                $jour->addWeek();
            }
        }

        $this->poserAnomalies($etudiant, $salle, $pointageAVerifier);
    }

    private function poserAnomalies(User $etudiant, Salle $salle, ?Pointage $pointage): void
    {
        if ($pointage) {
            Anomalie::create([
                'type' => 'SCORE_VISAGE_EN_BAISSE',
                'user_id' => $etudiant->id,
                'pointage_id' => $pointage->id,
                'detail' => [
                    'score_visage' => $pointage->score_visage,
                    'seuil' => (float) config('presence.seuil_visage'),
                ],
                'created_at' => $pointage->heure_arrivee,
            ]);
        }

        Anomalie::create([
            'type' => 'POSITIONS_IDENTIQUES',
            'user_id' => $etudiant->id,
            'detail' => [
                'latitude' => $salle->latitude,
                'longitude' => $salle->longitude,
                'occurrences' => 5,
            ],
            'created_at' => now()->subDays(4),
        ]);

        Anomalie::create([
            'type' => 'TENTATIVES_REPETEES',
            'user_id' => $etudiant->id,
            'detail' => ['tentatives' => 4, 'fenetre_min' => 10],
            'created_at' => now()->subDays(2),
            'traitee_le' => now()->subDay(),
        ]);
    }

    /**
     * Vecteur de visage factice : 16 × 16 valeurs centrées et normalisées
     * (norme 1), comme celui que calcule l'application mobile.
     *
     * @return array<int, float>
     */
    private function vecteurVisageDemo(): array
    {
        $valeurs = [];

        for ($y = 0; $y < 16; $y++) {
            for ($x = 0; $x < 16; $x++) {
                $dx = ($x - 7.5) / 7.5;
                $dy = ($y - 8.5) / 8.5;
                $valeurs[] = exp(-($dx * $dx * 1.6 + $dy * $dy * 1.2));
            }
        }

        $moyenne = array_sum($valeurs) / count($valeurs);
        $centrees = array_map(fn (float $v) => $v - $moyenne, $valeurs);
        $norme = sqrt(array_sum(array_map(fn (float $v) => $v * $v, $centrees)));

        return array_map(
            fn (float $v) => round($v / $norme, 6),
            $centrees,
        );
    }
}
