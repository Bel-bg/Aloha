<?php

namespace App\Http\Controllers;

use App\Models\Creneau;
use App\Models\Pointage;
use App\Models\User;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function index(): View
    {
        $date = now()->toDateString();

        $pointages = Pointage::query()
            ->with(['user', 'creneau.cours'])
            ->whereDate('date', $date)
            ->orderByDesc('heure_arrivee')
            ->get();

        return view('dashboard', [
            'date' => now(),
            'total' => $pointages->count(),
            'aLHeure' => $pointages->where('statut', Pointage::STATUT_A_L_HEURE)->count(),
            'enRetard' => $pointages->where('statut', Pointage::STATUT_EN_RETARD)->count(),
            'aVerifier' => $pointages->where('statut', Pointage::STATUT_A_VERIFIER)->count(),
            'refuses' => $pointages->where('statut', Pointage::STATUT_REFUSE)->count(),
            'enAttente' => User::where('role', User::ROLE_ETUDIANT)->where('statut', User::STATUT_EN_ATTENTE)->count(),
            'derniers' => $pointages->take(12),
            'grille' => $this->grillePresences(),
            'libellesCouleurs' => [
                'vert' => 'À l\'heure',
                'jaune' => 'En retard',
                'rouge' => 'Absent ou refusé',
                'gris' => 'Aucune séance',
            ],
        ]);
    }

    /**
     * Grille façon contributions GitHub : une ligne par étudiant,
     * une colonne par jour sur les 84 derniers jours (12 semaines).
     *
     * @return array{jours: array<int, array{cle: string, libelle: string}>, lignes: array<int, array{etudiant: User, cases: array<string, string>}>, debut: \Illuminate\Support\Carbon, fin: \Illuminate\Support\Carbon}
     */
    private function grillePresences(): array
    {
        $fin = now()->startOfDay();
        $debut = $fin->copy()->subDays(83);

        $jours = [];
        $datesParJourSemaine = [];

        for ($jour = $debut->copy(); $jour->lte($fin); $jour->addDay()) {
            $cle = $jour->toDateString();
            $jours[] = [
                'cle' => $cle,
                'libelle' => $jour->translatedFormat('D j M'),
            ];
            $datesParJourSemaine[$jour->isoWeekday()][] = $cle;
        }

        $creneauxParCours = Creneau::query()
            ->where('actif', true)
            ->orderBy('debut')
            ->get()
            ->groupBy('cours_id');

        $etudiants = User::query()
            ->where('role', User::ROLE_ETUDIANT)
            ->whereHas('cours')
            ->with(['cours' => fn ($query) => $query->select('cours.id')])
            ->orderBy('name')
            ->get();

        $pointages = Pointage::query()
            ->whereIn('user_id', $etudiants->pluck('id'))
            ->whereDate('date', '>=', $debut->toDateString())
            ->whereDate('date', '<=', $fin->toDateString())
            ->get();

        $parEtudiant = [];

        foreach ($pointages as $pointage) {
            $date = $pointage->date->toDateString();
            $parEtudiant[$pointage->user_id][$date][$pointage->creneau_id] = $pointage->statut;
        }

        $priorite = ['gris' => 0, 'vert' => 1, 'jaune' => 2, 'rouge' => 3];
        $lignes = [];

        foreach ($etudiants as $etudiant) {
            $cases = array_fill_keys(array_column($jours, 'cle'), 'gris');

            foreach ($etudiant->cours as $cours) {
                foreach ($creneauxParCours->get($cours->id, []) as $creneau) {
                    foreach ($datesParJourSemaine[$creneau->jour_semaine] ?? [] as $date) {
                        $statut = $parEtudiant[$etudiant->id][$date][$creneau->id] ?? null;

                        $couleur = match ($statut) {
                            Pointage::STATUT_A_L_HEURE => 'vert',
                            Pointage::STATUT_EN_RETARD, Pointage::STATUT_A_VERIFIER => 'jaune',
                            default => 'rouge',
                        };

                        if ($priorite[$couleur] > $priorite[$cases[$date]]) {
                            $cases[$date] = $couleur;
                        }
                    }
                }
            }

            $lignes[] = [
                'etudiant' => $etudiant,
                'cases' => $cases,
            ];
        }

        return [
            'jours' => $jours,
            'lignes' => $lignes,
            'debut' => $debut,
            'fin' => $fin,
        ];
    }
}
