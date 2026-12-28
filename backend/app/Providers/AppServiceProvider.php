<?php

namespace App\Providers;

use Composer\CaBundle\CaBundle;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        // PHP on Windows often has no trusted certificate list of its own.
        Http::globalOptions(['verify' => CaBundle::getSystemCaRootBundlePath()]);

        $perDay = fn (string $name, string $limit) => RateLimiter::for(
            $name,
            fn (Request $request) => Limit::perDay(config($limit))
                ->by($name.':'.$request->attributes->get('firebase_uid'))
                ->response(fn () => response()->json(['message' => __('You have reached today\'s limit. Please try again tomorrow.')], 429)),
        );

        RateLimiter::for('account', fn (Request $request) => Limit::perMinute(config('verify.requests_per_minute'))
            ->by('account:'.$request->attributes->get('firebase_uid'))
            ->response(fn () => response()->json(['message' => __('Too many requests. Please wait a minute.')], 429)));

        $perDay('reports', 'verify.daily_report_limit');
    }
}
