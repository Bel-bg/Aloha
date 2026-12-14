<?php

namespace Tests\Unit;

use App\Services\GeoService;
use PHPUnit\Framework\TestCase;

class GeoServiceTest extends TestCase
{
    public function test_distance_entre_deux_points_connus(): void
    {
        $geo = new GeoService;

        // 0,01 degré de latitude vaut environ 1112 mètres.
        $distance = $geo->distanceMetres(6.3703, 2.3912, 6.3803, 2.3912);

        $this->assertEqualsWithDelta(1112, $distance, 5);
    }

    public function test_distance_nulle_sur_le_meme_point(): void
    {
        $geo = new GeoService;

        $this->assertEqualsWithDelta(0, $geo->distanceMetres(6.3703, 2.3912, 6.3703, 2.3912), 0.001);
    }

    public function test_similarite_cosinus_de_vecteurs_identiques(): void
    {
        $geo = new GeoService;

        $this->assertEqualsWithDelta(1.0, $geo->similariteCosinus([0.2, 0.4, 0.6], [0.2, 0.4, 0.6]), 0.0001);
    }

    public function test_similarite_cosinus_de_vecteurs_orthogonaux(): void
    {
        $geo = new GeoService;

        $this->assertEqualsWithDelta(0.0, $geo->similariteCosinus([1, 0, 0], [0, 1, 0]), 0.0001);
    }

    public function test_similarite_cosinus_vecteurs_incompatibles(): void
    {
        $geo = new GeoService;

        $this->assertSame(0.0, $geo->similariteCosinus([1, 0], [1, 0, 0]));
    }
}
