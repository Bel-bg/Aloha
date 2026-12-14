<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class RoleTest extends TestCase
{
    use RefreshDatabase;

    public function test_un_etudiant_ne_peut_pas_ouvrir_le_dashboard(): void
    {
        $etudiant = User::factory()->etudiant()->create();

        $this->actingAs($etudiant)->get('/dashboard')->assertForbidden();
    }

    public function test_un_enseignant_ouvre_le_dashboard(): void
    {
        $enseignant = User::factory()->create();

        $this->actingAs($enseignant)->get('/dashboard')->assertOk();
    }

    public function test_un_jeton_etudiant_ne_peut_pas_appeler_une_route_enseignant(): void
    {
        $enseignant = User::factory()->create();
        $jeton = $enseignant->createToken('web')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer '.$jeton)
            ->getJson('/api/me')
            ->assertStatus(403);
    }

    public function test_un_visiteur_est_redirige_vers_la_connexion(): void
    {
        $this->get('/dashboard')->assertRedirect('/login');
    }

    public function test_un_etudiant_ne_peut_pas_se_connecter_au_web(): void
    {
        $etudiant = User::factory()->etudiant()->create([
            'email' => 'etudiant@aloha.test',
            'password' => 'motdepasse123',
        ]);

        $this->post('/login', [
            'email' => 'etudiant@aloha.test',
            'password' => 'motdepasse123',
        ])->assertSessionHasErrors('email');

        $this->assertGuest();
    }
}
