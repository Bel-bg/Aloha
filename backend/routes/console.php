<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Schedule::command('app:detecter-anomalies')->dailyAt('02:00');
Schedule::command('app:purger-photos-enrolement')->dailyAt('02:30');
