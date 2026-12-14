<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\StreamedResponse;

class CompteController extends Controller
{
    public function index(): View
    {
        $comptes = User::query()
            ->where('role', User::ROLE_ETUDIANT)
            ->where('statut', User::STATUT_EN_ATTENTE)
            ->with('doublonVisage')
            ->orderBy('visage_enrole_le')
            ->get();

        return view('comptes.index', [
            'comptes' => $comptes,
            'totalActifs' => User::where('role', User::ROLE_ETUDIANT)->where('statut', User::STATUT_ACTIF)->count(),
            'totalRefuses' => User::where('role', User::ROLE_ETUDIANT)->where('statut', User::STATUT_REFUSE)->count(),
        ]);
    }

    public function valider(User $user): RedirectResponse
    {
        $this->exigerEtudiant($user);

        $user->forceFill(['statut' => User::STATUT_ACTIF])->save();
        $this->supprimerPhoto($user);

        return back()->with('succes', 'Compte validé.');
    }

    public function refuser(User $user): RedirectResponse
    {
        $this->exigerEtudiant($user);

        $user->forceFill(['statut' => User::STATUT_REFUSE])->save();
        $user->tokens()->delete();
        $this->supprimerPhoto($user);

        return back()->with('succes', 'Compte refusé.');
    }

    public function reinitialiser(User $user): RedirectResponse
    {
        $this->exigerEtudiant($user);

        $this->supprimerPhoto($user);

        $user->forceFill([
            'statut' => User::STATUT_IMPORTE,
            'password' => null,
            'visage_vecteur' => null,
            'visage_enrole_le' => null,
            'photo_enrolement' => null,
            'visage_doublon_id' => null,
        ])->save();

        $user->tokens()->delete();
        $user->devices()->delete();

        return back()->with('succes', 'Compte réinitialisé.');
    }

    /**
     * Photo d'enrôlement, servie uniquement à l'enseignant connecté.
     */
    public function photo(User $user): StreamedResponse
    {
        $this->exigerEtudiant($user);

        $disque = Storage::disk(config('presence.disque_photos'));

        abort_unless($user->photo_enrolement && $disque->exists($user->photo_enrolement), 404);

        return $disque->response($user->photo_enrolement, null, [
            'Cache-Control' => 'no-store, private',
        ]);
    }

    private function supprimerPhoto(User $user): void
    {
        if ($user->photo_enrolement) {
            Storage::disk(config('presence.disque_photos'))->delete($user->photo_enrolement);
            $user->forceFill(['photo_enrolement' => null])->save();
        }
    }

    private function exigerEtudiant(User $user): void
    {
        abort_unless($user->role === User::ROLE_ETUDIANT, 404);
    }
}
