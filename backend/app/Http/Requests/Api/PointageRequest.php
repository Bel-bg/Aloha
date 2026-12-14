<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class PointageRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'salle_qr' => ['required', 'string', 'max:191'],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'precision_m' => ['required', 'numeric', 'min:0'],
            'position_simulee' => ['required', 'boolean'],
            'vecteur_visage' => ['required', 'array', 'min:3'],
            'vecteur_visage.*' => ['numeric'],
            'vivacite_ok' => ['required', 'boolean'],
            'device_id' => ['required', 'string', 'max:191'],
        ];
    }
}
