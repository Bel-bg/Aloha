<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureRole
{
    /**
     * Exige un rôle. Un étudiant ne peut pas ouvrir le dashboard,
     * l'enseignant n'a pas de jeton d'API.
     */
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $user = $request->user();

        if (! $user) {
            abort(401);
        }

        if (! in_array($user->role, $roles, true)) {
            if ($request->is('api/*') || $request->expectsJson()) {
                return response()->json([
                    'message' => 'Accès réservé.',
                    'code' => 'ACCES_REFUSE',
                    'details' => (object) [],
                ], 403);
            }

            abort(403, 'Accès réservé.');
        }

        return $next($request);
    }
}
