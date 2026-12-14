<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\PointageRequest;
use App\Http\Resources\PointageResource;
use App\Services\PointageService;
use Illuminate\Http\JsonResponse;

class PointageController extends Controller
{
    public function __construct(private readonly PointageService $service) {}

    /**
     * Pointer. Le serveur horodate et vérifie tout.
     */
    public function store(PointageRequest $request): JsonResponse
    {
        $pointage = $this->service->pointer($request->user(), $request->validated());

        return (new PointageResource($pointage))
            ->response()
            ->setStatusCode(201);
    }
}
