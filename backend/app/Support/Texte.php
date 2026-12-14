<?php

namespace App\Support;

use Illuminate\Support\Str;

class Texte
{
    /**
     * Normalise un nom : sans accents, sans casse, sans espaces en trop.
     */
    public static function normaliser(?string $valeur): string
    {
        $valeur = Str::ascii((string) $valeur);
        $valeur = Str::lower($valeur);

        return trim((string) preg_replace('/\s+/u', ' ', $valeur));
    }
}
