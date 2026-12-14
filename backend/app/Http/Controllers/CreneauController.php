<?php

namespace App\Http\Controllers;

use App\Models\Cours;
use App\Models\Creneau;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class CreneauController extends Controller
{
    public function index(): View
    {
        $creneaux = Creneau::query()
            ->with('cours')
            ->orderBy('jour_semaine')
            ->orderBy('debut')
            ->get();

        return view('creneaux.index', [
            'creneaux' => $creneaux,
            'cours' => Cours::orderBy('intitule')->get(),
            'jours' => Creneau::$jours,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $donnees = $request->validate([
            'cours_id' => ['required', 'exists:cours,id'],
            'jour_semaine' => ['required', 'integer', 'between:1,7'],
            'debut' => ['required', 'date_format:H:i'],
            'fin' => ['required', 'date_format:H:i', 'after:debut'],
            'tolerance_retard_min' => ['required', 'integer', 'min:0', 'max:120'],
        ]);

        Creneau::create($donnees + ['actif' => true]);

        return back()->with('succes', 'Créneau ajouté.');
    }

    public function destroy(Creneau $creneau): RedirectResponse
    {
        $creneau->delete();

        return back()->with('succes', 'Créneau supprimé.');
    }
}
