<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SeanceResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $pointage = $this->pointage;

        return [
            'creneau_id' => $this->id,
            'cours' => $this->cours?->intitule,
            'debut' => $this->heureDebut(),
            'fin' => $this->heureFin(),
            'salle' => $this->cours?->salle?->nom,
            'pointage' => $pointage ? [
                'statut' => $pointage->statut,
                'heure_arrivee' => $pointage->heure_arrivee?->toIso8601String(),
            ] : null,
        ];
    }
}
