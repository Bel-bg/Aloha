<?php

namespace App\Http\Controllers;

use App\Models\Cours;
use App\Models\Creneau;
use App\Models\Pointage;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\View\View;

class PointageManuelController extends Controller
{
    public function create(): View
    {
        return view('pointage-manuel.create', [
            'cours' => Cours::with('creneaux')->orderBy('intitule')->get(),
            'etudiants' => User::where('role', User::ROLE_ETUDIANT)
                ->where('statut', User::STATUT_ACTIF)
                ->orderBy('name')
                ->get(),
            'date' => now()->toDateString(),
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $donnees = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'creneau_id' => ['required', 'exists:creneaux,id'],
            'date' => ['required', 'date'],
            'heure' => ['required', 'date_format:H:i'],
        ]);

        $creneau = Creneau::findOrFail($donnees['creneau_id']);

        $existe = Pointage::query()
            ->where('user_id', $donnees['user_id'])
            ->where('creneau_id', $creneau->id)
            ->whereDate('date', $donnees['date'])
            ->exists();

        if ($existe) {
            return back()->withErrors(['user_id' => 'Un pointage existe déjà pour cet étudiant, ce créneau et cette date.'])->withInput();
        }

        $arrivee = Carbon::parse($donnees['date'].' '.$donnees['heure']);
        $limite = Carbon::parse($donnees['date'].' '.$creneau->debut)
            ->addMinutes((int) $creneau->tolerance_retard_min);

        Pointage::create([
            'creneau_id' => $creneau->id,
            'date' => $donnees['date'],
            'user_id' => $donnees['user_id'],
            'statut' => $arrivee->lte($limite) ? Pointage::STATUT_A_L_HEURE : Pointage::STATUT_EN_RETARD,
            'source' => Pointage::SOURCE_MANUEL,
            'saisi_par' => $request->user()->id,
            'heure_arrivee' => $arrivee,
        ]);

        return back()->with('succes', 'Pointage manuel enregistré.');
    }
}
