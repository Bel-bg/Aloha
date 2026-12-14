<?php

namespace Tests\Feature\Api;

use App\Models\Cours;
use App\Models\Creneau;
use App\Models\Device;
use App\Models\Pointage;
use App\Models\Salle;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\TestCase;

class PointageTest extends TestCase
{
    use RefreshDatabase;

    private User $etudiant;

    private Salle $salle;

    private Creneau $creneau;

    protected function setUp(): void
    {
        parent::setUp();

        Carbon::setTestNow(Carbon::parse('2026-12-15 08:05:00'));

        $this->salle = Salle::factory()->create([
            'latitude' => 6.3703,
            'longitude' => 2.3912,
            'rayon_m' => 40,
        ]);

        $enseignant = User::factory()->create();

        $cours = Cours::factory()->create([
            'enseignant_id' => $enseignant->id,
            'salle_id' => $this->salle->id,
        ]);

        $this->creneau = Creneau::factory()->create([
            'cours_id' => $cours->id,
            'jour_semaine' => now()->isoWeekday(),
            'debut' => '08:00:00',
            'fin' => '10:00:00',
            'tolerance_retard_min' => 10,
        ]);

        $this->etudiant = User::factory()->etudiant()->create([
            'visage_vecteur' => [1.0, 0.0, 0.0],
        ]);

        $this->etudiant->cours()->attach($cours->id);

        Device::create([
            'user_id' => $this->etudiant->id,
            'device_id' => 'device-1',
            'lie_le' => now(),
            'actif' => true,
        ]);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();

        parent::tearDown();
    }

    private function donnees(array $surcharge = []): array
    {
        return array_merge([
            'salle_qr' => $this->salle->qr_token,
            'latitude' => 6.3703,
            'longitude' => 2.3912,
            'precision_m' => 10,
            'position_simulee' => false,
            'vecteur_visage' => [1.0, 0.0, 0.0],
            'vivacite_ok' => true,
            'device_id' => 'device-1',
        ], $surcharge);
    }

    private function jeton(): string
    {
        return $this->etudiant->createToken('device-1')->plainTextToken;
    }

    private function pointer(array $surcharge = [])
    {
        return $this->withHeader('Authorization', 'Bearer '.$this->jeton())
            ->postJson('/api/pointages', $this->donnees($surcharge));
    }

    public function test_pointage_a_l_heure(): void
    {
        $this->pointer()
            ->assertStatus(201)
            ->assertJsonPath('data.statut', Pointage::STATUT_A_L_HEURE)
            ->assertJsonPath('data.controles.position', 'ok')
            ->assertJsonPath('data.controles.visage', 'ok');

        $this->assertDatabaseHas('pointages', [
            'user_id' => $this->etudiant->id,
            'creneau_id' => $this->creneau->id,
            'date' => '2026-12-15',
            'statut' => Pointage::STATUT_A_L_HEURE,
        ]);
    }

    public function test_pointage_en_retard(): void
    {
        Carbon::setTestNow(Carbon::parse('2026-12-15 08:20:00'));

        $this->pointer()->assertStatus(201)->assertJsonPath('data.statut', Pointage::STATUT_EN_RETARD);
    }

    public function test_pointage_a_verifier_par_la_precision(): void
    {
        $this->pointer(['precision_m' => 30])
            ->assertStatus(201)
            ->assertJsonPath('data.statut', Pointage::STATUT_A_VERIFIER)
            ->assertJsonPath('data.controles.position', 'a_verifier');
    }

    public function test_pointage_a_verifier_par_le_visage(): void
    {
        $this->pointer(['vecteur_visage' => [1.0, 1.5, 0.0]])
            ->assertStatus(201)
            ->assertJsonPath('data.statut', Pointage::STATUT_A_VERIFIER)
            ->assertJsonPath('data.controles.visage', 'a_verifier');
    }

    public function test_qr_invalide(): void
    {
        $this->pointer(['salle_qr' => 'inconnu'])
            ->assertStatus(422)
            ->assertJsonPath('code', 'QR_INVALIDE');
    }

    public function test_aucun_creneau_ouvert(): void
    {
        Carbon::setTestNow(Carbon::parse('2026-12-15 14:00:00'));

        $this->pointer()
            ->assertStatus(422)
            ->assertJsonPath('code', 'AUCUN_CRENEAU_OUVERT');
    }

    public function test_deja_pointe(): void
    {
        $this->pointer()->assertStatus(201);

        $this->pointer()
            ->assertStatus(409)
            ->assertJsonPath('code', 'DEJA_POINTE');
    }

    public function test_position_simulee(): void
    {
        $this->pointer(['position_simulee' => true])
            ->assertStatus(422)
            ->assertJsonPath('code', 'POSITION_SIMULEE');
    }

    public function test_precision_insuffisante(): void
    {
        $this->pointer(['precision_m' => 80])
            ->assertStatus(422)
            ->assertJsonPath('code', 'PRECISION_INSUFFISANTE');
    }

    public function test_hors_zone(): void
    {
        $this->pointer(['latitude' => 6.3803])
            ->assertStatus(422)
            ->assertJsonPath('code', 'HORS_ZONE')
            ->assertJsonPath('details.rayon_m', 40);
    }

    public function test_visage_non_reconnu(): void
    {
        $this->pointer(['vecteur_visage' => [1.0, 2.0, 0.0]])
            ->assertStatus(422)
            ->assertJsonPath('code', 'VISAGE_NON_RECONNU');
    }

    public function test_vivacite_echouee(): void
    {
        $this->pointer(['vivacite_ok' => false])
            ->assertStatus(422)
            ->assertJsonPath('code', 'VIVACITE_ECHOUEE');
    }

    public function test_appareil_non_lie(): void
    {
        $this->pointer(['device_id' => 'autre-device'])
            ->assertStatus(403)
            ->assertJsonPath('code', 'APPAREIL_NON_LIE');
    }

    public function test_chaque_tentative_est_journalisee(): void
    {
        $this->pointer(['precision_m' => 80])->assertStatus(422);

        $this->assertDatabaseHas('pointage_tentatives', [
            'user_id' => $this->etudiant->id,
            'resultat' => 'PRECISION_INSUFFISANTE',
        ]);
    }
}
