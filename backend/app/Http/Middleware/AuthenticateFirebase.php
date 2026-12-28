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
            $claims = $this->verifier->verify((string) $request->bearerToken());
        } catch (ConnectionException|RequestException $e) {
            report($e);

            return response()->json(['message' => __('Login could not be checked. Please try again.')], 503);
        } catch (Throwable) {
            return response()->json(['message' => __('Please log in again.')], 401);
        }

        $request->attributes->set('firebase_uid', $claims->sub);
        $request->attributes->set('firebase_email_verified', ($claims->email_verified ?? false) === true);
        $request->attributes->set('quota_id', $this->quotaId($claims));
        $request->attributes->set('firebase_auth_time', (int) ($claims->auth_time ?? 0));

        return $next($request);
    }

    /** Follows the mailbox, so deleting and recreating an account doesn't reset the daily limits. */
    private function quotaId(object $claims): string
    {
        $email = $claims->email ?? null;
        if (! is_string($email) || ! str_contains($email, '@')) {
            return $claims->sub;
        }

        [$name, $domain] = explode('@', mb_strtolower($email), 2);
        $name = explode('+', $name)[0];
        if (in_array($domain, ['gmail.com', 'googlemail.com'], true)) {
            [$name, $domain] = [str_replace('.', '', $name), 'gmail.com'];
        }

        return hash('sha256', "{$name}@{$domain}");
    }
}
