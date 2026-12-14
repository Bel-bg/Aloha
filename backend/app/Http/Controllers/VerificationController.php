<?php

namespace App\Http\Controllers;

use App\Models\Pointage;
use Illuminate\Http\RedirectResponse;
use Illuminate\Support\Carbon;
use Illuminate\View\View;

class VerificationController extends Controller
{
    public function index(): View
    {
        $pointages = Pointage::query()
            ->with(['user', 'creneau.cours'])
            ->where('statut', Pointage::STATUT_A_VERIFIER)
            ->orderByDesc('date')
            ->orderByDesc('heure_arrivee')
            ->get();

        return view('verifications.index', ['pointages' => $pointages]);
    }

    public function valider(Pointage $pointage): RedirectResponse
    {
        abort_unless($pointage->statut === Pointage::STATUT_A_VERIFIER, 404);

        $pointage->update(['statut' => $this->statutHoraire($pointage)]);

        return back()->with('succes', 'Pointage validé.');
    }

    public function refuser(Pointage $pointage): RedirectResponse
    {
        abort_unless($pointage->statut === Pointage::STATUT_A_VERIFIER, 404);

        $pointage->update(['statut' => Pointage::STATUT_REFUSE]);

        return back()->with('succes', 'Pointage refusé.');
    }

    private function statutHoraire(Pointage $pointage): string
    {
        $limite = Carbon::createFromFormat('H:i:s', $pointage->creneau->debut)
            ->addMinutes((int) $pointage->creneau->tolerance_retard_min);

        return $pointage->heure_arrivee->format('H:i:s') <= $limite->format('H:i:s')
            ? Pointage::STATUT_A_L_HEURE
            : Pointage::STATUT_EN_RETARD;
    }
}
