<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Throwable;

class HealthController extends Controller
{
    public function __invoke(): JsonResponse
    {
        try {
            DB::select('select 1');
            $database = true;
        } catch (Throwable $e) {
            report($e);
            $database = false;
        }

        return response()->json([
            'service' => 'VeriFy API',
            'status' => $database ? 'ok' : 'degraded',
            'database' => $database,
        ], $database ? 200 : 503);
    }
}
