<?php

namespace Tests\Feature\Api;

use App\Models\Device;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ConnexionTest extends TestCase
{
    use RefreshDatabase;

    private function etudiant(string $statut = User::STATUT_ACTIF): User
    {
        $etudiant = User::factory()->etudiant()->create([
            'matricule' => 'ET001',
            'password' => 'motdepasse123',
            'statut' => $statut,
        ]);

        Device::create([
            'user_id' => $etudiant->id,
            'device_id' => 'device-1',
            'nom' => 'Pixel',
            'lie_le' => now(),
            'actif' => true,
        ]);

        return $etudiant;
    }

    private function donnees(array $surcharge = []): array
    {
        return array_merge([
            'matricule' => 'ET001',
            'password' => 'motdepasse123',
            'device_id' => 'device-1',
            'device_name' => 'Pixel',
        ], $surcharge);
    }

    public function test_connexion_reussie(): void
    {
        $this->etudiant();

        $this->postJson('/api/login', $this->donnees())
            ->assertOk()
            ->assertJsonStructure(['data' => ['user', 'token']]);
    }

    public function test_mauvais_appareil(): void
    {
        $this->etudiant();

        $this->postJson('/api/login', $this->donnees(['device_id' => 'autre-device']))
            ->assertStatus(403)
            ->assertJsonPath('code', 'APPAREIL_NON_LIE');
    }

    public function test_compte_refuse(): void
    {
        $this->etudiant(User::STATUT_REFUSE);

        $this->postJson('/api/login', $this->donnees())
            ->assertStatus(403)
            ->assertJsonPath('code', 'COMPTE_NON_ACTIF');
    }

    public function test_mauvais_mot_de_passe(): void
    {
        $this->etudiant();

        $this->postJson('/api/login', $this->donnees(['password' => 'faux']))
            ->assertStatus(422)
            ->assertJsonPath('code', 'IDENTIFIANTS_INVALIDES');
    }

    public function test_limite_de_debit(): void
    {
        $this->etudiant();

        for ($i = 0; $i < 6; $i++) {
            $this->postJson('/api/login', $this->donnees(['password' => 'faux']));
        }

        $this->postJson('/api/login', $this->donnees(['password' => 'faux']))
            ->assertStatus(429);
    }
}
