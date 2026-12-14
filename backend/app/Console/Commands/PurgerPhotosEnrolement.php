<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Storage;

class PurgerPhotosEnrolement extends Command
{
    protected $signature = 'app:purger-photos-enrolement';

    protected $description = 'Supprime les photos d\'enrôlement sans décision depuis plus de 7 jours';

    public function handle(): int
    {
        $limite = now()->subDays((int) config('presence.purge_photos_jours'));
        $disque = Storage::disk(config('presence.disque_photos'));

        $comptes = User::query()
            ->whereNotNull('photo_enrolement')
            ->where('statut', User::STATUT_EN_ATTENTE)
            ->where('visage_enrole_le', '<', $limite)
            ->get();

        foreach ($comptes as $compte) {
            $disque->delete($compte->photo_enrolement);
            $compte->forceFill(['photo_enrolement' => null])->save();
        }

        $this->info($comptes->count().' photo(s) supprimée(s).');

        return self::SUCCESS;
    }
}
