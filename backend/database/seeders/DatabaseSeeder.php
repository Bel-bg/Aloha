<?php

namespace Database\Seeders;

use App\Models\Salle;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Crée l'enseignant et la salle unique.
     */
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => env('ENSEIGNANT_EMAIL', 'enseignant@aloha.test')],
            [
                'name' => env('ENSEIGNANT_NOM', 'Enseignant'),
                'password' => env('ENSEIGNANT_PASSWORD', 'password'),
                'role' => User::ROLE_ENSEIGNANT,
                'statut' => User::STATUT_ACTIF,
            ],
        );

        Salle::firstOrCreate(
            ['nom' => env('SALLE_NOM', 'Salle A')],
            [
                'latitude' => (float) env('SALLE_LATITUDE', 6.3703),
                'longitude' => (float) env('SALLE_LONGITUDE', 2.3912),
                'rayon_m' => (int) env('SALLE_RAYON_M', 40),
                'qr_token' => Salle::nouveauToken(),
            ],
        );

        $this->call(EtudiantDemoSeeder::class);
    }
}
