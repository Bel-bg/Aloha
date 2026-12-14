<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureStatut
{
    /**
     * Exige un statut de compte précis, par exemple `actif`.
     */
    public function handle(Request $request, Closure $next, string ...$statuts): Response
    {
        $user = $request->user();

        if (! $user) {
            abort(401);
        }

        if (! in_array($user->statut, $statuts, true)) {
            if ($request->is('api/*') || $request->expectsJson()) {
                return response()->json([
                    'message' => 'Compte non actif.',
                    'code' => 'COMPTE_NON_ACTIF',
                    'details' => (object) [],
                ], 403);
            }

            abort(403, 'Compte non actif.');
        }

        return $next($request);
    }
}
