<?php

namespace App\Http\Middleware;

use App\Services\FirebaseTokenVerifier;
use Closure;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\RequestException;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use Throwable;

class AuthenticateFirebase
{
    public function __construct(private FirebaseTokenVerifier $verifier) {}

    public function handle(Request $request, Closure $next): Response
    {
        try {
            $uid = $this->verifier->verify((string) $request->bearerToken());
        } catch (ConnectionException|RequestException $e) {
            report($e);

            return response()->json(['message' => 'Login could not be checked. Please try again.'], 503);
        } catch (Throwable) {
            return response()->json(['message' => 'Please log in again.'], 401);
        }

        $request->attributes->set('firebase_uid', $uid);

        return $next($request);
    }
}
