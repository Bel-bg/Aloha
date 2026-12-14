<?php

namespace App\Console\Commands;

use App\Models\Anomalie;
use App\Models\Pointage;
use App\Models\PointageTentative;
use Illuminate\Console\Command;
use Illuminate\Support\Carbon;

class DetecterAnomalies extends Command
{
    protected $signature = 'app:detecter-anomalies';

    protected $description = 'Détecte les anomalies de pointage de la journée';

    public function handle(): int
    {
        $debut = now()->startOfDay();
        $fin = now()->endOfDay();

        $this->positionsSimulees($debut, $fin);
        $this->tentativesRepetees($debut, $fin);
        $this->positionsIdentiques($debut, $fin);
        $this->scoresEnBaisse($debut, $fin);

        $this->info('Détection terminée.');

        return self::SUCCESS;
    }

    private function positionsSimulees(Carbon $debut, Carbon $fin): void
    {
        $tentatives = PointageTentative::query()
            ->where('resultat', 'POSITION_SIMULEE')
            ->whereBetween('created_at', [$debut, $fin])
            ->get()
            ->groupBy('user_id');

        foreach ($tentatives as $userId => $groupe) {
            Anomalie::firstOrCreate(
                [
                    'type' => 'POSITION_SIMULEE',
                    'user_id' => $userId,
                    'created_at' => $debut,
                ],
                ['detail' => ['tentatives' => $groupe->count()]],
            );
        }
    }

    private function tentativesRepetees(Carbon $debut, Carbon $fin): void
    {
        $echecs = PointageTentative::query()
            ->whereBetween('created_at', [$debut, $fin])
            ->whereNotIn('resultat', [
                Pointage::STATUT_A_L_HEURE,
                Pointage::STATUT_EN_RETARD,
                Pointage::STATUT_A_VERIFIER,
            ])
            ->get()
            ->groupBy('user_id');

        foreach ($echecs as $userId => $groupe) {
            if ($groupe->count() < 5) {
                continue;
            }

            Anomalie::firstOrCreate(
                [
                    'type' => 'TENTATIVES_REPETEES',
                    'user_id' => $userId,
                    'created_at' => $debut,
                ],
                ['detail' => ['tentatives' => $groupe->count()]],
            );
        }
    }

    private function positionsIdentiques(Carbon $debut, Carbon $fin): void
    {
        $pointages = Pointage::query()
            ->whereBetween('heure_arrivee', [$debut, $fin])
            ->whereNotNull('latitude')
            ->get();

        $groupes = $pointages->groupBy(fn (Pointage $pointage) => implode('|', [
            $pointage->creneau_id,
            $pointage->date->toDateString(),
            $pointage->latitude,
            $pointage->longitude,
        ]));

        foreach ($groupes as $groupe) {
            if ($groupe->pluck('user_id')->unique()->count() < 2) {
                continue;
            }

            foreach ($groupe as $pointage) {
                Anomalie::firstOrCreate(
                    [
                        'type' => 'POSITIONS_IDENTIQUES',
                        'user_id' => $pointage->user_id,
                        'pointage_id' => $pointage->id,
                    ],
                    ['detail' => ['autres' => $groupe->pluck('user_id')->reject(fn ($id) => $id === $pointage->user_id)->values()->all()]],
                );
            }
        }
    }

    private function scoresEnBaisse(Carbon $debut, Carbon $fin): void
    {
        $pointages = Pointage::query()
            ->whereBetween('heure_arrivee', [$debut, $fin])
            ->whereNotNull('score_visage')
            ->where('score_visage', '<', (float) config('presence.seuil_visage'))
            ->get();

        foreach ($pointages as $pointage) {
            Anomalie::firstOrCreate(
                [
                    'type' => 'SCORE_VISAGE_EN_BAISSE',
                    'user_id' => $pointage->user_id,
                    'pointage_id' => $pointage->id,
                ],
                ['detail' => ['score_visage' => $pointage->score_visage]],
            );
        }
    }
}
