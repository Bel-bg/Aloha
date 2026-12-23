<?php

namespace App\Http\Controllers\Api;

use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\LoginRequest;
use App\Http\Requests\Api\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\Anomalie;
use App\Models\Device;
use App\Models\User;
use App\Support\Texte;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    /**
     * Activer un compte importé par l'enseignant.
     */
    public function register(RegisterRequest $request): JsonResponse
    {
        $donnees = $request->validated();

        $etudiant = User::query()
            ->where('matricule', $donnees['matricule'])
            ->where('role', User::ROLE_ETUDIANT)
            ->first();

        $nomCorrespond = $etudiant
            && Texte::normaliser($etudiant->name) === Texte::normaliser($donnees['nom']);

        if (! $etudiant || $etudiant->statut !== User::STATUT_IMPORTE || ! $nomCorrespond) {
            throw ApiException::make(
                'IDENTIFIANTS_INVALIDES',
                'Matricule ou nom incorrect.',
            );
        }

        $appareilExistant = Device::where('device_id', $donnees['device_id'])->first();

        if ($appareilExistant && $appareilExistant->user_id !== $etudiant->id) {
            Anomalie::create([
                'type' => 'TENTATIVE_APPAREIL_DEJA_LIE',
                'user_id' => $etudiant->id,
                'detail' => [
                    'device_id' => $donnees['device_id'],
                    'appareil_de' => $appareilExistant->user_id,
                ],
                'created_at' => now(),
            ]);

            throw ApiException::make('APPAREIL_NON_LIE', 'Cet appareil est déjà lié à un autre compte.', 403);
        }

        $etudiant->password = $donnees['password'];
        $etudiant->email = $donnees['email'] ?? null;
        $etudiant->statut = User::STATUT_VISAGE_REQUIS;
        $etudiant->save();

        Device::updateOrCreate(
            ['device_id' => $donnees['device_id']],
            [
                'user_id' => $etudiant->id,
                'nom' => $donnees['device_name'] ?? null,
                'lie_le' => now(),
                'actif' => true,
            ],
        );

        $jeton = $etudiant->createToken($donnees['device_id'])->plainTextToken;

        return response()->json([
            'data' => [
                'user' => new UserResource($etudiant),
                'token' => $jeton,
            ],
        ], 201);
    }

    /**
     * Connexion de l'étudiant, émission d'un jeton Sanctum.
     */
    public function login(LoginRequest $request): JsonResponse
    {
        $donnees = $request->validated();

        $etudiant = User::query()
            ->where('matricule', $donnees['matricule'])
            ->where('role', User::ROLE_ETUDIANT)
            ->first();

        if (! $etudiant || ! $etudiant->password || ! Hash::check($donnees['password'], $etudiant->password)) {
            throw ApiException::make('IDENTIFIANTS_INVALIDES', 'Matricule ou mot de passe incorrect.');
        }

        if (! in_array($etudiant->statut, User::STATUTS_CONNEXION, true)) {
            throw ApiException::make('COMPTE_NON_ACTIF', 'Votre compte n\'est pas actif.', 403);
        }

        $appareil = Device::query()
            ->where('user_id', $etudiant->id)
            ->where('device_id', $donnees['device_id'])
            ->where('actif', true)
            ->first();

        if (! $appareil) {
            throw ApiException::make('APPAREIL_NON_LIE', 'Cet appareil n\'est pas lié à votre compte.', 403);
        }

        $etudiant->tokens()->where('name', $donnees['device_id'])->delete();

        $jeton = $etudiant->createToken($donnees['device_id'])->plainTextToken;

        return response()->json([
            'data' => [
                'user' => new UserResource($etudiant),
                'token' => $jeton,
            ],
        ]);
    }

    /**
     * Révoquer le jeton courant.
     */
    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json(['message' => 'Déconnecté.']);
    }
}
