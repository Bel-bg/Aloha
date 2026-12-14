<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Salle extends Model
{
    use HasFactory;

    protected $fillable = ['nom', 'latitude', 'longitude', 'rayon_m', 'qr_token'];

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'rayon_m' => 'integer',
        ];
    }

    public function cours(): HasMany
    {
        return $this->hasMany(Cours::class);
    }

    public static function nouveauToken(): string
    {
        return bin2hex(random_bytes(20));
    }
}
