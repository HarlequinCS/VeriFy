<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RequireVerifiedEmail
{
    public function handle(Request $request, Closure $next): Response
    {
        if (config('verify.require_verified_email') && ! $request->attributes->get('firebase_email_verified')) {
            return response()->json([
                'message' => __('Please verify your email first. You need the latest version of VeriFy.'),
                'code' => 'email_unverified',
            ], 403);
        }

        return $next($request);
    }
}
