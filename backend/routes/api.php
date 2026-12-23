<?php

use App\Http\Controllers\HealthController;
use App\Http\Controllers\ReportController;
use App\Http\Controllers\ScanController;
use App\Http\Middleware\AuthenticateFirebase;
use Illuminate\Support\Facades\Route;

Route::get('/health', HealthController::class);

Route::middleware(AuthenticateFirebase::class)->group(function () {
    Route::get('/scan/limits', [ScanController::class, 'limits']);
    Route::post('/scan/message', [ScanController::class, 'message']);
    Route::post('/scan/url', [ScanController::class, 'url']);
    Route::post('/reports', [ReportController::class, 'store'])->middleware('throttle:reports');
    Route::get('/reports/trending', [ReportController::class, 'trending']);
});
