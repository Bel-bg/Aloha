<?php

namespace App\Http\Controllers;

use App\Models\Anomalie;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AnomalieController extends Controller
{
    public function index(Request $request): View
    {
        $filtre = $request->query('etat', 'ouvertes');

        $anomalies = Anomalie::query()
            ->with(['user', 'pointage.creneau.cours'])
            ->when($filtre === 'ouvertes', fn ($query) => $query->whereNull('traitee_le'))
            ->when($filtre === 'traitees', fn ($query) => $query->whereNotNull('traitee_le'))
            ->orderByDesc('created_at')
            ->paginate(30)
            ->withQueryString();

        return view('anomalies.index', [
            'anomalies' => $anomalies,
            'filtre' => $filtre,
        ]);
    }

    public function traiter(Anomalie $anomalie): RedirectResponse
    {
        $anomalie->update(['traitee_le' => now()]);

        return back()->with('succes', 'Anomalie traitée.');
    }
}
