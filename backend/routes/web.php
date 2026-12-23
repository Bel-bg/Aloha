<?php

use App\Http\Controllers\AnomalieController;
use App\Http\Controllers\CompteController;
use App\Http\Controllers\CoursController;
use App\Http\Controllers\CreneauController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\EtudiantController;
use App\Http\Controllers\ExportController;
use App\Http\Controllers\PointageManuelController;
use App\Http\Controllers\PresenceController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\SalleController;
use App\Http\Controllers\VerificationController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return auth()->check()
        ? redirect()->route('dashboard')
        : redirect()->route('login');
});

Route::middleware(['auth', 'role:enseignant'])->group(function () {
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');

    Route::get('/comptes', [CompteController::class, 'index'])->name('comptes.index');
    Route::post('/comptes/{user}/valider', [CompteController::class, 'valider'])->name('comptes.valider');
    Route::post('/comptes/{user}/refuser', [CompteController::class, 'refuser'])->name('comptes.refuser');
    Route::post('/comptes/{user}/reinitialiser', [CompteController::class, 'reinitialiser'])->name('comptes.reinitialiser');
    Route::get('/comptes/{user}/photo', [CompteController::class, 'photo'])->name('comptes.photo');

    Route::get('/etudiants', [EtudiantController::class, 'index'])->name('etudiants.index');
    Route::post('/etudiants/import', [EtudiantController::class, 'import'])->name('etudiants.import');

    Route::get('/cours', [CoursController::class, 'index'])->name('cours.index');
    Route::post('/cours', [CoursController::class, 'store'])->name('cours.store');
    Route::post('/cours/{cours}/inscrire', [CoursController::class, 'inscrire'])->name('cours.inscrire');
    Route::delete('/cours/{cours}', [CoursController::class, 'destroy'])->name('cours.destroy');

    Route::get('/salle', [SalleController::class, 'edit'])->name('salle.edit');
    Route::put('/salle', [SalleController::class, 'update'])->name('salle.update');
    Route::post('/salle/qr/regenerer', [SalleController::class, 'regenerer'])->name('salle.regenerer');
    Route::get('/salle/qr-image', [SalleController::class, 'qr'])->name('salle.qr');
    Route::get('/salle/qr-pdf', [SalleController::class, 'qrPdf'])->name('salle.qr.pdf');

    Route::get('/emploi-du-temps', [CreneauController::class, 'index'])->name('creneaux.index');
    Route::post('/emploi-du-temps', [CreneauController::class, 'store'])->name('creneaux.store');
    Route::delete('/emploi-du-temps/{creneau}', [CreneauController::class, 'destroy'])->name('creneaux.destroy');

    Route::get('/presences', [PresenceController::class, 'index'])->name('presences.index');

    Route::get('/a-verifier', [VerificationController::class, 'index'])->name('verifications.index');
    Route::post('/a-verifier/{pointage}/valider', [VerificationController::class, 'valider'])->name('verifications.valider');
    Route::post('/a-verifier/{pointage}/refuser', [VerificationController::class, 'refuser'])->name('verifications.refuser');

    Route::get('/pointage-manuel', [PointageManuelController::class, 'create'])->name('pointage-manuel.create');
    Route::post('/pointage-manuel', [PointageManuelController::class, 'store'])->name('pointage-manuel.store');

    Route::get('/anomalies', [AnomalieController::class, 'index'])->name('anomalies.index');
    Route::post('/anomalies/{anomalie}/traiter', [AnomalieController::class, 'traiter'])->name('anomalies.traiter');

    Route::get('/exports', [ExportController::class, 'index'])->name('exports.index');
    Route::get('/exports/presences-csv', [ExportController::class, 'presencesCsv'])->name('exports.presences.csv');
    Route::get('/exports/presences-pdf', [ExportController::class, 'presencesPdf'])->name('exports.presences.pdf');
    Route::get('/exports/etudiants-csv', [ExportController::class, 'etudiantsCsv'])->name('exports.etudiants.csv');

    Route::get('/profile', [ProfileController::class, 'edit'])->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::put('/password', [\App\Http\Controllers\Auth\PasswordController::class, 'update'])->name('password.update');
});

require __DIR__.'/auth.php';
