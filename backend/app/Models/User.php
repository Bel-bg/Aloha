<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['matricule', 'name', 'email', 'password', 'role', 'statut', 'visage_vecteur', 'visage_enrole_le', 'photo_enrolement', 'visage_doublon_id'])]
#[Hidden(['password', 'remember_token', 'visage_vecteur'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    public const ROLE_ENSEIGNANT = 'enseignant';

    public const ROLE_ETUDIANT = 'etudiant';

    public const STATUT_IMPORTE = 'importe';

    public const STATUT_VISAGE_REQUIS = 'visage_requis';

    public const STATUT_EN_ATTENTE = 'en_attente';

    public const STATUT_ACTIF = 'actif';

    public const STATUT_REFUSE = 'refuse';

    public const STATUT_SUSPENDU = 'suspendu';

    public const STATUTS_CONNEXION = [
        self::STATUT_VISAGE_REQUIS,
        self::STATUT_EN_ATTENTE,
        self::STATUT_ACTIF,
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'visage_vecteur' => 'array',
            'visage_enrole_le' => 'datetime',
        ];
    }

    public function isEnseignant(): bool
    {
        return $this->role === self::ROLE_ENSEIGNANT;
    }

    public function isEtudiant(): bool
    {
        return $this->role === self::ROLE_ETUDIANT;
    }

    public function estActif(): bool
    {
        return $this->statut === self::STATUT_ACTIF;
    }

    public function devices(): HasMany
    {
        return $this->hasMany(Device::class);
    }

    public function cours(): BelongsToMany
    {
        return $this->belongsToMany(Cours::class, 'inscriptions')->withTimestamps();
    }

    public function pointages(): HasMany
    {
        return $this->hasMany(Pointage::class);
    }

    public function tentatives(): HasMany
    {
        return $this->hasMany(PointageTentative::class);
    }

    public function anomalies(): HasMany
    {
        return $this->hasMany(Anomalie::class);
    }

    public function doublonVisage()
    {
        return $this->belongsTo(self::class, 'visage_doublon_id');
    }
}
