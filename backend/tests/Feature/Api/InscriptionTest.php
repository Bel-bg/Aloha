<?php

namespace Tests\Feature\Api;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class InscriptionTest extends TestCase
{
    use RefreshDatabase;

    private function etudiantImporte(): User
    {
        return User::factory()->importe()->create([
            'matricule' => 'ET001',
            'name' => 'Jean Dossou',
        ]);
    }

    private function donnees(array $surcharge = []): array
    {
        return array_merge([
            'matricule' => 'ET001',
            'nom' => 'Jean Dossou',
            'password' => 'motdepasse123',
            'password_confirmation' => 'motdepasse123',
            'device_id' => 'device-1',
            'device_name' => 'Pixel',
        ], $surcharge);
    }

    public function test_matricule_inconnu(): void
    {
        $this->etudiantImporte();

        $this->postJson('/api/register', $this->donnees(['matricule' => 'ET999']))
            ->assertStatus(422)
            ->assertJsonPath('code', 'IDENTIFIANTS_INVALIDES');
    }

    public function test_nom_different(): void
    {
        $this->etudiantImporte();

        $this->postJson('/api/register', $this->donnees(['nom' => 'Autre Nom']))
            ->assertStatus(422)
            ->assertJsonPath('code', 'IDENTIFIANTS_INVALIDES');
    }

    public function test_nom_compare_sans_accents_ni_casse(): void
    {
        User::factory()->importe()->create([
            'matricule' => 'ET002',
            'name' => 'Sèna Adjovi',
        ]);

        $this->postJson('/api/register', $this->donnees([
            'matricule' => 'ET002',
            'nom' => '  SENA   adjovi ',
        ]))->assertStatus(201);
    }

    public function test_matricule_deja_active(): void
    {
        $this->etudiantImporte()->forceFill(['statut' => User::STATUT_ACTIF])->save();

        $this->postJson('/api/register', $this->donnees())
            ->assertStatus(422)
            ->assertJsonPath('code', 'IDENTIFIANTS_INVALIDES');
    }

    public function test_mot_de_passe_trop_court(): void
    {
        $this->etudiantImporte();

        $this->postJson('/api/register', $this->donnees([
            'password' => 'court',
            'password_confirmation' => 'court',
        ]))->assertStatus(422)->assertJsonValidationErrors('password');
    }

    public function test_inscription_reussie(): void
    {
        $etudiant = $this->etudiantImporte();

        $reponse = $this->postJson('/api/register', $this->donnees())
            ->assertStatus(201)
            ->assertJsonPath('data.user.statut', User::STATUT_VISAGE_REQUIS)
            ->assertJsonStructure(['data' => ['user', 'token']]);

        $this->assertNotEmpty($reponse->json('data.token'));
        $this->assertDatabaseHas('devices', [
            'user_id' => $etudiant->id,
            'device_id' => 'device-1',
        ]);
        $this->assertSame(User::STATUT_VISAGE_REQUIS, $etudiant->fresh()->statut);
    }
}
