<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pointages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('creneau_id')->constrained('creneaux')->cascadeOnDelete();
            $table->date('date');
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('device_id')->nullable();
            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();
            $table->float('precision_m')->nullable();
            $table->float('distance_m')->nullable();
            $table->float('score_visage')->nullable();
            $table->string('statut');
            $table->string('source')->default('app');
            $table->foreignId('saisi_par')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('heure_arrivee');
            $table->timestamps();

            $table->unique(['user_id', 'creneau_id', 'date']);
            $table->index(['date', 'statut']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pointages');
    }
};
