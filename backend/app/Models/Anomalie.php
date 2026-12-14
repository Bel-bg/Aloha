<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Anomalie extends Model
{
    use HasFactory;

    public const TYPES = [
        'TENTATIVE_APPAREIL_DEJA_LIE',
        'POSITIONS_IDENTIQUES',
        'SCORE_VISAGE_EN_BAISSE',
        'TENTATIVES_REPETEES',
        'POSITION_SIMULEE',
    ];

    public $timestamps = false;

    protected $fillable = ['type', 'user_id', 'pointage_id', 'detail', 'created_at', 'traitee_le'];

    protected function casts(): array
    {
        return [
            'detail' => 'array',
            'created_at' => 'datetime',
            'traitee_le' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function pointage(): BelongsTo
    {
        return $this->belongsTo(Pointage::class);
    }
}
