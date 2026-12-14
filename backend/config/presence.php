<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Seuils de présence
    |--------------------------------------------------------------------------
    |
    | Valeurs de départ, à calibrer dans la vraie salle.
    |
    */

    'precision_max_m' => (float) env('PRESENCE_PRECISION_MAX_M', 20),
    'precision_limite_m' => (float) env('PRESENCE_PRECISION_LIMITE_M', 50),
    'ouverture_avant_min' => (int) env('PRESENCE_OUVERTURE_AVANT_MIN', 15),
    'seuil_visage' => (float) env('PRESENCE_SEUIL_VISAGE', 0.60),
    'seuil_visage_limite' => (float) env('PRESENCE_SEUIL_VISAGE_LIMITE', 0.50),
    'seuil_unicite' => (float) env('PRESENCE_SEUIL_UNICITE', 0.80),

    /*
    |--------------------------------------------------------------------------
    | Disques
    |--------------------------------------------------------------------------
    */

    'disque_photos' => env('PRESENCE_DISQUE_PHOTOS', 'local'),
    'purge_photos_jours' => 7,

];
