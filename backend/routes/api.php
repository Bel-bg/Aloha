<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\HistoriqueController;
use App\Http\Controllers\Api\MeController;
use App\Http\Controllers\Api\PointageController;
use App\Http\Controllers\Api\SeanceController;
use App\Http\Controllers\Api\VisageController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:6,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:6,1');

Route::middleware(['auth:sanctum', 'role:etudiant'])->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [MeController::class, 'show']);
    Route::post('/me/visage', [VisageController::class, 'store']);

    Route::middleware('statut:actif')->group(function () {
        Route::get('/seances/aujourdhui', [SeanceController::class, 'aujourdhui']);
        Route::post('/pointages', [PointageController::class, 'store'])->middleware('throttle:10,1');
        Route::get('/me/historique', [HistoriqueController::class, 'index']);
        Route::get('/me/statistiques', [HistoriqueController::class, 'statistiques']);
    });
});
