<?php

namespace App\Http\Controllers\Api;

use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\VisageRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\GeoService;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;

class VisageController extends Controller
{
    public function __construct(private readonly GeoService $geo) {}

    /**
     * Enrôlement du visage : vecteur et selfie.
     */
    public function store(VisageRequest $request): JsonResponse
    {
        $etudiant = $request->user();

        if ($etudiant->statut !== User::STATUT_VISAGE_REQUIS) {
            throw ApiException::make('COMPTE_NON_ACTIF', 'L\'enrôlement du visage n\'est pas attendu pour ce compte.', 403);
        }

        $vecteur = $request->vecteur();

        if ($vecteur === null) {
            throw ApiException::make('VECTEUR_INVALIDE', 'Le vecteur du visage est invalide.');
        }

        $seuil = (float) config('presence.seuil_unicite');
        $doublon = null;
        $meilleurScore = 0.0;

        $autres = User::query()
            ->whereNotNull('visage_vecteur')
            ->where('id', '!=', $etudiant->id)
            ->get(['id', 'name', 'visage_vecteur']);

        foreach ($autres as $autre) {
            $score = $this->geo->similariteCosinus($vecteur, (array) $autre->visage_vecteur);

            if ($score > $meilleurScore) {
                $meilleurScore = $score;
                $doublon = $autre;
            }
        }

        $disque = config('presence.disque_photos');

        if ($etudiant->photo_enrolement) {
            Storage::disk($disque)->delete($etudiant->photo_enrolement);
        }

        $chemin = $request->file('photo')->store('enrolements', $disque);

        $etudiant->forceFill([
            'visage_vecteur' => $vecteur,
            'visage_enrole_le' => now(),
            'photo_enrolement' => $chemin,
            'statut' => User::STATUT_EN_ATTENTE,
            'visage_doublon_id' => $meilleurScore >= $seuil ? $doublon?->id : null,
        ])->save();

        return response()->json([
            'data' => [
                'user' => new UserResource($etudiant->fresh()),
                'alerte_doublon' => $meilleurScore >= $seuil,
                'score_unicite' => round($meilleurScore, 3),
            ],
        ]);
    }
}
