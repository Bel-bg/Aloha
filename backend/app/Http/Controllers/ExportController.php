<?php

namespace App\Http\Controllers;

use App\Models\Cours;
use App\Models\User;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ExportController extends Controller
{
    public function index(): View
    {
        return view('exports.index', [
            'cours' => Cours::orderBy('intitule')->get(),
            'date' => now()->toDateString(),
        ]);
    }

    public function presencesCsv(Request $request, PresenceController $presences): StreamedResponse
    {
        $date = Carbon::parse($request->query('date', now()->toDateString()))->startOfDay();
        $lignes = $presences->lignes($date, $request->query('cours_id'));

        $nom = 'presences-'.$date->toDateString().'.csv';

        return response()->streamDownload(function () use ($lignes) {
            $sortie = fopen('php://output', 'w');
            fwrite($sortie, "\xEF\xBB\xBF");
            fputcsv($sortie, ['Date', 'Cours', 'Début', 'Fin', 'Matricule', 'Nom', 'Statut', 'Heure d\'arrivée', 'Source'], ';');

            foreach ($lignes as $ligne) {
                fputcsv($sortie, [
                    $ligne['creneau']->cours?->intitule,
                    $ligne['creneau']->heureDebut(),
                    $ligne['creneau']->heureFin(),
                    $ligne['etudiant']->matricule,
                    $ligne['etudiant']->name,
                    $ligne['pointage']?->libelleStatut() ?? 'Absent',
                    $ligne['pointage']?->heure_arrivee?->format('H:i'),
                    $ligne['pointage']?->source ?? '',
                ], ';');
            }

            fclose($sortie);
        }, $nom, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    public function presencesPdf(Request $request, PresenceController $presences): Response
    {
        $date = Carbon::parse($request->query('date', now()->toDateString()))->startOfDay();
        $lignes = $presences->lignes($date, $request->query('cours_id'));

        $pdf = Pdf::loadView('exports.presences-pdf', [
            'date' => $date,
            'lignes' => $lignes,
        ]);

        return $pdf->download('presences-'.$date->toDateString().'.pdf');
    }

    public function etudiantsCsv(): StreamedResponse
    {
        $etudiants = User::query()
            ->where('role', User::ROLE_ETUDIANT)
            ->with('cours')
            ->orderBy('name')
            ->get();

        return response()->streamDownload(function () use ($etudiants) {
            $sortie = fopen('php://output', 'w');
            fwrite($sortie, "\xEF\xBB\xBF");
            fputcsv($sortie, ['Matricule', 'Nom', 'Statut', 'Cours', 'Pointages'], ';');

            foreach ($etudiants as $etudiant) {
                fputcsv($sortie, [
                    $etudiant->matricule,
                    $etudiant->name,
                    $etudiant->statut,
                    $etudiant->cours->pluck('intitule')->implode(', '),
                    $etudiant->pointages()->count(),
                ], ';');
            }

            fclose($sortie);
        }, 'etudiants-'.Str::slug(now()->toDateString()).'.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }
}
