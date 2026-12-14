<?php

namespace App\Http\Controllers;

use App\Models\Salle;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;
use Barryvdh\DomPDF\Facade\Pdf;
use SimpleSoftwareIO\QrCode\Facades\QrCode;
use Symfony\Component\HttpFoundation\Response;

class SalleController extends Controller
{
    public function edit(): View
    {
        return view('salle.edit', [
            'salle' => Salle::query()->orderBy('id')->first(),
        ]);
    }

    public function update(Request $request): RedirectResponse
    {
        $donnees = $request->validate([
            'nom' => ['required', 'string', 'max:255'],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'rayon_m' => ['required', 'integer', 'min:5', 'max:500'],
        ]);

        $salle = Salle::query()->orderBy('id')->first();

        if ($salle) {
            $salle->update($donnees);
        } else {
            Salle::create($donnees + ['qr_token' => Salle::nouveauToken()]);
        }

        return back()->with('succes', 'Salle enregistrée.');
    }

    public function regenerer(): RedirectResponse
    {
        $salle = Salle::query()->orderBy('id')->firstOrFail();
        $salle->update(['qr_token' => Salle::nouveauToken()]);

        return back()->with('succes', 'QR régénéré. Imprimez le nouveau.');
    }

    /**
     * Image du QR de la salle, à imprimer.
     */
    public function qr(): Response
    {
        $salle = Salle::query()->orderBy('id')->firstOrFail();

        $image = QrCode::format('svg')
            ->size(320)
            ->margin(1)
            ->errorCorrection('H')
            ->generate($salle->qr_token);

        return response((string) $image, 200, [
            'Content-Type' => 'image/svg+xml',
            'Cache-Control' => 'no-store, private',
        ]);
    }

    /**
     * Feuille A4 paysage avec le QR de la salle, à imprimer et coller.
     */
    public function qrPdf(): Response
    {
        $salle = Salle::query()->orderBy('id')->firstOrFail();

        $qr = QrCode::format('svg')
            ->size(320)
            ->margin(1)
            ->errorCorrection('H')
            ->generate($salle->qr_token);

        $pdf = Pdf::loadView('salle.qr-pdf', [
            'salle' => $salle,
            'qrDataUri' => 'data:image/svg+xml;base64,'.base64_encode((string) $qr),
        ])->setPaper('a4', 'landscape');

        return $pdf->download('qr-salle-'.$salle->id.'.pdf');
    }
}
