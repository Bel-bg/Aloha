<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class VisageRequest extends FormRequest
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
            'vecteur' => ['required'],
            'photo' => ['required', 'image', 'max:5120'],
        ];
    }

    /**
     * Le vecteur arrive en JSON dans un champ multipart.
     *
     * @return array<int, float>|null
     */
    public function vecteur(): ?array
    {
        $vecteur = $this->input('vecteur');

        if (is_string($vecteur)) {
            $vecteur = json_decode($vecteur, true);
        }

        if (! is_array($vecteur) || $vecteur === []) {
            return null;
        }

        foreach ($vecteur as $valeur) {
            if (! is_numeric($valeur)) {
                return null;
            }
        }

        return array_map('floatval', array_values($vecteur));
    }
}
