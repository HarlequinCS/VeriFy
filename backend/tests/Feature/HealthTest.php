<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\DB;
use RuntimeException;
use Tests\TestCase;

class HealthTest extends TestCase
{
    public function test_reports_ok_when_database_is_up(): void
    {
        $this->getJson('/api/health')
            ->assertOk()
            ->assertJson(['status' => 'ok', 'database' => true]);
    }

    public function test_reports_degraded_when_database_is_down(): void
    {
        DB::shouldReceive('select')->andThrow(new RuntimeException('down'));

        $this->getJson('/api/health')
            ->assertStatus(503)
            ->assertJson(['status' => 'degraded', 'database' => false]);
    }
}
