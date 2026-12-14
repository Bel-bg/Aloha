<?php

namespace App\Http\Controllers;

use App\Models\Cours;
use App\Models\Salle;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class CoursController extends Controller
{
    public function index(): View
    {
        $cours = Cours::query()
            ->with(['salle', 'creneaux'])
            ->withCount('etudiants')
            ->orderBy('intitule')
            ->get();

        return view('cours.index', [
            'cours' => $cours,
            'salles' => Salle::orderBy('nom')->get(),
            'etudiants' => User::where('role', User::ROLE_ETUDIANT)
                ->whereIn('statut', [User::STATUT_IMPORTE, User::STATUT_ACTIF, User::STATUT_VISAGE_REQUIS, User::STATUT_EN_ATTENTE])
                ->orderBy('name')
                ->get(),
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $donnees = $request->validate([
            'intitule' => ['required', 'string', 'max:255'],
            'salle_id' => ['nullable', 'exists:salles,id'],
        ]);

        Cours::create([
            'intitule' => $donnees['intitule'],
            'salle_id' => $donnees['salle_id'] ?? null,
            'enseignant_id' => $request->user()->id,
        ]);

        return back()->with('succes', 'Cours créé.');
    }

    public function inscrire(Request $request, Cours $cours): RedirectResponse
    {
        $donnees = $request->validate([
            'user_ids' => ['required', 'array'],
            'user_ids.*' => ['integer', 'exists:users,id'],
        ]);

        $cours->etudiants()->syncWithoutDetaching($donnees['user_ids']);

        return back()->with('succes', 'Étudiants inscrits.');
    }

    public function destroy(Cours $cours): RedirectResponse
    {
        $cours->delete();

        return back()->with('succes', 'Cours supprimé.');
    }
}
