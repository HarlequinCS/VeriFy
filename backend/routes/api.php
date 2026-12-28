<?php

use App\Http\Controllers\AccountController;
use App\Http\Controllers\HealthController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\ReportController;
use App\Http\Controllers\ScanController;
use App\Http\Middleware\AuthenticateFirebase;
use App\Http\Middleware\RequireVerifiedEmail;
use Illuminate\Support\Facades\Route;

Route::get('/health', HealthController::class);

Route::middleware([AuthenticateFirebase::class, 'throttle:account'])->group(function () {
    Route::get('/profile', [ProfileController::class, 'show']);
    Route::put('/profile', [ProfileController::class, 'update']);
    Route::put('/profile/quiz', [ProfileController::class, 'quiz']);
    Route::get('/account/export', [AccountController::class, 'export']);
    Route::delete('/account', [AccountController::class, 'destroy']);

    Route::get('/scan/limits', [ScanController::class, 'limits']);
    Route::get('/reports/trending', [ReportController::class, 'trending']);

    Route::middleware(RequireVerifiedEmail::class)->group(function () {
        Route::post('/scan/message', [ScanController::class, 'message']);
        Route::post('/scan/url', [ScanController::class, 'url']);
        Route::post('/scan/{historyId}/feedback', [ScanController::class, 'feedback']);
        Route::post('/reports', [ReportController::class, 'store'])->middleware('throttle:reports');
    });
});
