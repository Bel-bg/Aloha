<?php

namespace App\Http\Controllers;

use App\Models\Cours;
use App\Models\Creneau;
use App\Models\Pointage;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\View\View;

class PresenceController extends Controller
{
    public function index(Request $request): View
    {
        $date = Carbon::parse($request->query('date', now()->toDateString()))->startOfDay();
        $coursId = $request->query('cours_id');

        return view('presences.index', [
            'date' => $date,
            'coursId' => $coursId,
            'cours' => Cours::orderBy('intitule')->get(),
            'lignes' => $this->lignes($date, $coursId),
        ]);
    }

    /**
     * @return array<int, array{creneau: Creneau, etudiant: \App\Models\User, pointage: ?Pointage}>
     */
    public function lignes(Carbon $date, ?string $coursId): array
    {
        $creneaux = Creneau::query()
            ->with('cours')
            ->where('jour_semaine', $date->isoWeekday())
            ->when($coursId, fn ($query) => $query->where('cours_id', $coursId))
            ->orderBy('debut')
            ->get();

        $lignes = [];

        foreach ($creneaux as $creneau) {
            $etudiants = $creneau->cours->etudiants()->orderBy('name')->get();
            $pointages = Pointage::query()
                ->where('creneau_id', $creneau->id)
                ->whereDate('date', $date->toDateString())
                ->get()
                ->keyBy('user_id');

            foreach ($etudiants as $etudiant) {
                $lignes[] = [
                    'creneau' => $creneau,
                    'etudiant' => $etudiant,
                    'pointage' => $pointages->get($etudiant->id),
                ];
            }
        }

        return $lignes;
    }
}
