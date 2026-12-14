<?php

namespace Database\Factories;

use App\Models\Cours;
use App\Models\Salle;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Cours>
 */
class CoursFactory extends Factory
{
    protected $model = Cours::class;

    public function definition(): array
    {
        return [
            'intitule' => 'Flutter',
            'enseignant_id' => User::factory(),
            'salle_id' => Salle::factory(),
        ];
    }
}
