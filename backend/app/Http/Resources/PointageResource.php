<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PointageResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $this->resource->loadMissing('creneau.cours');

        return [
            'id' => $this->id,
            'statut' => $this->statut,
            'heure_arrivee' => $this->heure_arrivee?->toIso8601String(),
            'date' => $this->date?->toDateString(),
            'creneau' => [
                'id' => $this->creneau?->id,
                'cours' => $this->creneau?->cours?->intitule,
                'debut' => $this->creneau?->heureDebut(),
                'fin' => $this->creneau?->heureFin(),
            ],
            'controles' => [
                'position' => $this->controlePosition(),
                'visage' => $this->controleVisage(),
                'appareil' => $this->source === 'manuel' ? 'manuel' : ($this->device_id ? 'ok' : 'absent'),
            ],
        ];
    }

    private function controlePosition(): string
    {
        if ($this->precision_m === null) {
            return 'absent';
        }

        return $this->precision_m <= (float) config('presence.precision_max_m') ? 'ok' : 'a_verifier';
    }

    private function controleVisage(): string
    {
        if ($this->score_visage === null) {
            return 'absent';
        }

        return $this->score_visage >= (float) config('presence.seuil_visage') ? 'ok' : 'a_verifier';
    }
}
