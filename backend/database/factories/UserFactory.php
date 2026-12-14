<?php

namespace Database\Factories;

use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * @extends Factory<User>
 */
class UserFactory extends Factory
{
    /**
     * The current password being used by the factory.
     */
    protected static ?string $password;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'email_verified_at' => now(),
            'password' => static::$password ??= Hash::make('password'),
            'remember_token' => Str::random(10),
            'role' => User::ROLE_ENSEIGNANT,
            'statut' => User::STATUT_ACTIF,
        ];
    }

    /**
     * Indicate that the model's email address should be unverified.
     */
    public function unverified(): static
    {
        return $this->state(fn (array $attributes) => [
            'email_verified_at' => null,
        ]);
    }

    public function etudiant(): static
    {
        return $this->state(fn (array $attributes) => [
            'email' => null,
            'matricule' => 'ET'.fake()->unique()->numerify('#####'),
            'role' => User::ROLE_ETUDIANT,
            'statut' => User::STATUT_ACTIF,
        ]);
    }

    public function importe(): static
    {
        return $this->etudiant()->state(fn (array $attributes) => [
            'password' => null,
            'statut' => User::STATUT_IMPORTE,
        ]);
    }

    public function enAttente(): static
    {
        return $this->etudiant()->state(fn (array $attributes) => [
            'statut' => User::STATUT_EN_ATTENTE,
            'visage_vecteur' => [0.1, 0.2, 0.3],
            'visage_enrole_le' => now(),
        ]);
    }
}
