<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

class Pointage extends Model
{
    use HasFactory;

    public const STATUT_A_L_HEURE = 'a_l_heure';

    public const STATUT_EN_RETARD = 'en_retard';

    public const STATUT_A_VERIFIER = 'a_verifier';

    public const STATUT_REFUSE = 'refuse';

    public const SOURCE_APP = 'app';

    public const SOURCE_MANUEL = 'manuel';

    protected $fillable = [
        'creneau_id', 'date', 'user_id', 'device_id', 'latitude', 'longitude',
        'precision_m', 'distance_m', 'score_visage', 'statut', 'source',
        'saisi_par', 'heure_arrivee',
    ];

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'precision_m' => 'float',
            'distance_m' => 'float',
            'score_visage' => 'float',
            'heure_arrivee' => 'datetime',
        ];
    }

    /**
     * La date est stockée en clair au format Y-m-d.
     */
    protected function date(): Attribute
    {
        return Attribute::make(
            get: fn ($valeur) => $valeur ? Carbon::parse($valeur) : null,
            set: fn ($valeur) => $valeur ? Carbon::parse($valeur)->toDateString() : null,
        );
    }

    public static array $libelles = [
        self::STATUT_A_L_HEURE => 'À l\'heure',
        self::STATUT_EN_RETARD => 'En retard',
        self::STATUT_A_VERIFIER => 'À vérifier',
        self::STATUT_REFUSE => 'Refusé',
    ];

    public function libelleStatut(): string
    {
        return self::$libelles[$this->statut] ?? $this->statut;
    }

    public function creneau(): BelongsTo
    {
        return $this->belongsTo(Creneau::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function saisiPar(): BelongsTo
    {
        return $this->belongsTo(User::class, 'saisi_par');
    }
}
