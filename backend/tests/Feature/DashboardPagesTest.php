<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\Creneau;
use App\Models\Device;
use App\Models\Pointage;
use App\Models\Salle;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DashboardPagesTest extends TestCase
{
    use RefreshDatabase;

    private User $enseignant;

    private Salle $salle;

    private Creneau $creneau;

    private User $etudiant;

    protected function setUp(): void
    {
        parent::setUp();

        $this->enseignant = User::factory()->create();
        $this->salle = Salle::factory()->create();

        $cours = Cours::factory()->create([
            'enseignant_id' => $this->enseignant->id,
            'salle_id' => $this->salle->id,
        ]);

        $this->creneau = Creneau::factory()->create([
            'cours_id' => $cours->id,
            'jour_semaine' => now()->isoWeekday(),
        ]);

        $this->etudiant = User::factory()->enAttente()->create();
        $this->etudiant->cours()->attach($cours->id);

        Device::create([
            'user_id' => $this->etudiant->id,
            'device_id' => 'device-1',
            'lie_le' => now(),
            'actif' => true,
        ]);
    }

    public function test_toutes_les_pages_du_dashboard_s_affichent(): void
    {
        Pointage::create([
            'creneau_id' => $this->creneau->id,
            'date' => now()->toDateString(),
            'user_id' => $this->etudiant->id,
            'device_id' => 'device-1',
            'latitude' => 6.3703,
            'longitude' => 2.3912,
            'precision_m' => 10,
            'distance_m' => 2,
            'score_visage' => 0.9,
            'statut' => Pointage::STATUT_A_VERIFIER,
            'source' => Pointage::SOURCE_APP,
            'heure_arrivee' => now(),
        ]);

        $pages = [
            '/dashboard',
            '/comptes',
            '/etudiants',
            '/cours',
            '/salle',
            '/salle/qr-image',
            '/emploi-du-temps',
            '/presences',
            '/a-verifier',
            '/pointage-manuel',
            '/anomalies',
            '/exports',
            '/profile',
        ];

        foreach ($pages as $page) {
            $this->actingAs($this->enseignant)
                ->get($page)
                ->assertOk();
        }

        $this->actingAs($this->enseignant)
            ->get('/exports/presences-csv')
            ->assertOk();

        $this->actingAs($this->enseignant)
            ->get('/exports/etudiants-csv')
            ->assertOk();

        $this->actingAs($this->enseignant)
            ->get('/exports/presences-pdf')
            ->assertOk();

        $this->actingAs($this->enseignant)
            ->get('/salle/qr-pdf')
            ->assertOk()
            ->assertHeader('content-type', 'application/pdf');
    }

    public function test_la_grille_de_presences_affiche_les_couleurs(): void
    {
        Pointage::create([
            'creneau_id' => $this->creneau->id,
            'date' => now()->toDateString(),
            'user_id' => $this->etudiant->id,
            'device_id' => 'device-1',
            'latitude' => 6.3703,
            'longitude' => 2.3912,
            'precision_m' => 10,
            'distance_m' => 2,
            'score_visage' => 0.9,
            'statut' => Pointage::STATUT_A_L_HEURE,
            'source' => Pointage::SOURCE_APP,
            'heure_arrivee' => now(),
        ]);

        $autre = User::factory()->enAttente()->create();
        $autre->cours()->attach($this->creneau->cours_id);

        $this->actingAs($this->enseignant)
            ->get('/dashboard')
            ->assertOk()
            ->assertSee('Grille de présences')
            ->assertSee('carre-vert', false)
            ->assertSee('carre-rouge', false)
            ->assertSee('carre-gris', false);
    }
}
