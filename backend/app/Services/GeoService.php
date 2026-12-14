<?php

namespace App\Services;

class GeoService
{
    /**
     * Distance en mètres entre deux points (formule de Haversine).
     */
    public function distanceMetres(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $r = 6371000;
        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);
        $a = sin($dLat / 2) ** 2
           + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;

        return 2 * $r * asin(sqrt($a));
    }

    /**
     * Similarité cosinus entre deux vecteurs. Renvoie 0 si le calcul est impossible.
     *
     * @param  array<int, float|int>  $a
     * @param  array<int, float|int>  $b
     */
    public function similariteCosinus(array $a, array $b): float
    {
        $a = array_values(array_map('floatval', $a));
        $b = array_values(array_map('floatval', $b));

        if ($a === [] || count($a) !== count($b)) {
            return 0.0;
        }

        $produit = 0.0;
        $normeA = 0.0;
        $normeB = 0.0;

        foreach ($a as $i => $valeur) {
            $produit += $valeur * $b[$i];
            $normeA += $valeur ** 2;
            $normeB += $b[$i] ** 2;
        }

        if ($normeA <= 0.0 || $normeB <= 0.0) {
            return 0.0;
        }

        return $produit / (sqrt($normeA) * sqrt($normeB));
    }
}
