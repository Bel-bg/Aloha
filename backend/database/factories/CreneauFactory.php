<?php

namespace Database\Factories;

use App\Models\Cours;
use App\Models\Creneau;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Creneau>
 */
class CreneauFactory extends Factory
{
    protected $model = Creneau::class;

    public function definition(): array
    {
        return [
            'cours_id' => Cours::factory(),
            'jour_semaine' => now()->isoWeekday(),
            'debut' => '08:00:00',
            'fin' => '10:00:00',
            'tolerance_retard_min' => 10,
            'actif' => true,
        ];
    }
}
