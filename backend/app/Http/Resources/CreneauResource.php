<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CreneauResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'cours' => $this->cours?->intitule,
            'debut' => $this->heureDebut(),
            'fin' => $this->heureFin(),
        ];
    }
}
