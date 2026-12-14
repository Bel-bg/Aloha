<?php

namespace Database\Factories;

use App\Models\Salle;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Salle>
 */
class SalleFactory extends Factory
{
    protected $model = Salle::class;

    public function definition(): array
    {
        return [
            'nom' => 'Salle A',
            'latitude' => 6.3703,
            'longitude' => 2.3912,
            'rayon_m' => 40,
            'qr_token' => Salle::nouveauToken(),
        ];
    }
}
