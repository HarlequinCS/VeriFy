<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\View;
use Illuminate\Support\Str;
use Symfony\Component\HttpFoundation\Response;

class SecurityHeaders
{
    public function handle(Request $request, Closure $next): Response
    {
        $nonce = Str::random(32);
        View::share('nonce', $nonce);
        $response = $next($request);

        // Firebase is only contacted by the account deletion page.
        $firebase = 'https://identitytoolkit.googleapis.com';
        if (app()->environment('local') && config('verify.firebase.auth_emulator')) {
            $firebase = 'http://'.config('verify.firebase.auth_emulator');
        }
        $response->headers->set('Content-Security-Policy', implode('; ', [
            "default-src 'none'", "img-src 'self'", "style-src 'nonce-{$nonce}'", "script-src 'nonce-{$nonce}'",
            "connect-src 'self' {$firebase}", "form-action 'none'", "base-uri 'none'", "frame-ancestors 'none'",
        ]));
        $response->headers->set('X-Frame-Options', 'DENY');
        $response->headers->set('X-Content-Type-Options', 'nosniff');
        $response->headers->set('Referrer-Policy', 'no-referrer');
        $response->headers->set('Strict-Transport-Security', 'max-age=31536000');
        $response->headers->remove('X-Powered-By');

        return $response;
    }
}
