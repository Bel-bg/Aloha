<?php

namespace App\Http\Controllers;

use App\Models\Cours;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class EtudiantController extends Controller
{
    public function index(Request $request): View
    {
        $recherche = trim((string) $request->query('recherche'));
        $statut = $request->query('statut');

        $etudiants = User::query()
            ->where('role', User::ROLE_ETUDIANT)
            ->when($recherche !== '', function ($query) use ($recherche) {
                $query->where(function ($q) use ($recherche) {
                    $q->where('name', 'like', "%{$recherche}%")
                        ->orWhere('matricule', 'like', "%{$recherche}%");
                });
            })
            ->when($statut, fn ($query) => $query->where('statut', $statut))
            ->withCount('pointages')
            ->orderBy('name')
            ->paginate(25)
            ->withQueryString();

        return view('etudiants.index', [
            'etudiants' => $etudiants,
            'cours' => Cours::orderBy('intitule')->get(),
            'recherche' => $recherche,
            'statut' => $statut,
            'statuts' => [
                User::STATUT_IMPORTE,
                User::STATUT_VISAGE_REQUIS,
                User::STATUT_EN_ATTENTE,
                User::STATUT_ACTIF,
                User::STATUT_REFUSE,
                User::STATUT_SUSPENDU,
            ],
        ]);
    }

    /**
     * Import CSV : matricule, nom.
     */
    public function import(Request $request): RedirectResponse
    {
        $donnees = $request->validate([
            'fichier' => ['required', 'file', 'mimes:csv,txt', 'max:2048'],
            'cours_id' => ['nullable', 'exists:cours,id'],
        ]);

        $contenu = file_get_contents($donnees['fichier']->getRealPath());
        $lignes = preg_split('/\r\n|\r|\n/', (string) $contenu);

        $crees = 0;
        $doublons = 0;
        $invalides = 0;

        DB::transaction(function () use ($lignes, $donnees, &$crees, &$doublons, &$invalides) {
            foreach ($lignes as $index => $ligne) {
                $ligne = trim($ligne);

                if ($ligne === '') {
                    continue;
                }

                $colonnes = str_getcsv($ligne);

                if ($index === 0 && isset($colonnes[0]) && mb_strtolower(trim($colonnes[0])) === 'matricule') {
                    continue;
                }

                $matricule = trim((string) ($colonnes[0] ?? ''));
                $nom = trim((string) ($colonnes[1] ?? ''));

                if ($matricule === '' || $nom === '') {
                    $invalides++;

                    continue;
                }

                if (User::where('matricule', $matricule)->exists()) {
                    $doublons++;

                    continue;
                }

                $etudiant = User::create([
                    'matricule' => $matricule,
                    'name' => $nom,
                    'role' => User::ROLE_ETUDIANT,
                    'statut' => User::STATUT_IMPORTE,
                ]);

                if (! empty($donnees['cours_id'])) {
                    $etudiant->cours()->syncWithoutDetaching([$donnees['cours_id']]);
                }

                $crees++;
            }
        });

        return back()->with('succes', "{$crees} compte(s) créé(s), {$doublons} doublon(s) ignoré(s), {$invalides} ligne(s) invalide(s).");
    }
}
