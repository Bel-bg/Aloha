<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Inscription extends Model
{
    use HasFactory;

    protected $fillable = ['cours_id', 'user_id'];

    public function cours(): BelongsTo
    {
        return $this->belongsTo(Cours::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
