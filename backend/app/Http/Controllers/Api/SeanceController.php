<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\SeanceResource;
use App\Models\Creneau;
use App\Models\Pointage;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class SeanceController extends Controller
{
    /**
     * Créneaux du jour et état du pointage.
     */
    public function aujourdhui(Request $request): AnonymousResourceCollection
    {
        $etudiant = $request->user();
        $date = now()->toDateString();

        $creneaux = Creneau::query()
            ->with(['cours.salle'])
            ->whereIn('cours_id', $etudiant->cours()->pluck('cours.id'))
            ->where('actif', true)
            ->where('jour_semaine', now()->isoWeekday())
            ->orderBy('debut')
            ->get();

        $pointages = Pointage::query()
            ->where('user_id', $etudiant->id)
            ->whereDate('date', $date)
            ->whereIn('creneau_id', $creneaux->pluck('id'))
            ->get()
            ->keyBy('creneau_id');

        $creneaux->each(function (Creneau $creneau) use ($pointages) {
            $creneau->setRelation('pointage', $pointages->get($creneau->id));
        });

        return SeanceResource::collection($creneaux);
    }
}
