<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Creneau extends Model
{
    use HasFactory;

    protected $table = 'creneaux';

    protected $fillable = ['cours_id', 'jour_semaine', 'debut', 'fin', 'tolerance_retard_min', 'actif'];

    protected function casts(): array
    {
        return [
            'jour_semaine' => 'integer',
            'tolerance_retard_min' => 'integer',
            'actif' => 'boolean',
        ];
    }

    public static array $jours = [
        1 => 'Lundi',
        2 => 'Mardi',
        3 => 'Mercredi',
        4 => 'Jeudi',
        5 => 'Vendredi',
        6 => 'Samedi',
        7 => 'Dimanche',
    ];

    public function cours(): BelongsTo
    {
        return $this->belongsTo(Cours::class);
    }

    public function pointages(): HasMany
    {
        return $this->hasMany(Pointage::class);
    }

    /**
     * Heure de début au format HH:MM.
     */
    public function heureDebut(): string
    {
        return substr((string) $this->debut, 0, 5);
    }

    public function heureFin(): string
    {
        return substr((string) $this->fin, 0, 5);
    }
}
