<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('anomalies', function (Blueprint $table) {
            $table->id();
            $table->string('type');
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('pointage_id')->nullable()->constrained('pointages')->nullOnDelete();
            $table->json('detail')->nullable();
            $table->timestamp('created_at')->nullable();
            $table->timestamp('traitee_le')->nullable();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('anomalies');
    }
};
