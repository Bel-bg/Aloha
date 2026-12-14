<?php

namespace App\Http\Controllers;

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
        ]);
    }
}
