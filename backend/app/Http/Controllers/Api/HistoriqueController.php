<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PointageResource;
use App\Models\Creneau;
use App\Models\Pointage;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class HistoriqueController extends Controller
{
    /**
     * Historique paginé des pointages de l'étudiant.
     */
    public function index(Request $request): AnonymousResourceCollection
    {
        $pointages = Pointage::query()
            ->with('creneau.cours')
            ->where('user_id', $request->user()->id)
            ->orderByDesc('date')
            ->orderByDesc('heure_arrivee')
            ->paginate(20);

        return PointageResource::collection($pointages);
    }

    /**
     * Taux de présence et d'absence depuis l'activation du compte.
     */
    public function statistiques(Request $request): JsonResponse
    {
        $etudiant = $request->user();

        $creneaux = Creneau::query()
            ->whereIn('cours_id', $etudiant->cours()->pluck('cours.id'))
            ->where('actif', true)
            ->get();

        $debut = ($etudiant->visage_enrole_le ?? $etudiant->created_at ?? now())->copy()->startOfDay();
        $fin = now()->startOfDay();

        $attendues = 0;

        foreach ($creneaux as $creneau) {
            $jour = $debut->copy();
            $decalage = ((int) $creneau->jour_semaine - $jour->isoWeekday() + 7) % 7;
            $jour->addDays($decalage);

            while ($jour->lte($fin)) {
                $attendues++;
                $jour->addWeek();
            }
        }

        $pointages = Pointage::query()
            ->where('user_id', $etudiant->id)
            ->whereDate('date', '>=', $debut->toDateString())
            ->get();

        $presences = $pointages->whereIn('statut', [
            Pointage::STATUT_A_L_HEURE,
            Pointage::STATUT_EN_RETARD,
            Pointage::STATUT_A_VERIFIER,
        ])->count();

        $retards = $pointages->where('statut', Pointage::STATUT_EN_RETARD)->count();
        $aVerifier = $pointages->where('statut', Pointage::STATUT_A_VERIFIER)->count();
        $refuses = $pointages->where('statut', Pointage::STATUT_REFUSE)->count();
        $absences = max(0, $attendues - $presences);

        return response()->json([
            'data' => [
                'seances_attendues' => $attendues,
                'presences' => $presences,
                'retards' => $retards,
                'a_verifier' => $aVerifier,
                'refuses' => $refuses,
                'absences' => $absences,
                'taux_presence' => $attendues > 0 ? round($presences / $attendues * 100, 1) : 0.0,
                'taux_absence' => $attendues > 0 ? round($absences / $attendues * 100, 1) : 0.0,
            ],
        ]);
    }
}
