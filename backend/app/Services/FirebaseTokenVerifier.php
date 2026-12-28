<?php

namespace App\Services;

use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use UnexpectedValueException;

class FirebaseTokenVerifier
{
    private const CERTS = 'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com';

    /** @return object The checked claims. "sub" is the Firebase user ID. */
    public function verify(string $token): object
    {
        $claims = $this->usesEmulator() ? $this->decodeUnsigned($token) : $this->decodeSigned($token);
        $project = config('verify.firebase.project_id');
        $uid = $claims->sub ?? null;

        if (! $project
            || ($claims->aud ?? null) !== $project
            || ($claims->iss ?? null) !== "https://securetoken.google.com/{$project}"
            || ! is_int($claims->exp ?? null) || $claims->exp < time() - 60
            || ($claims->auth_time ?? PHP_INT_MAX) > time() + 60
            || ! is_string($uid) || $uid === '' || strlen($uid) > 128) {
            throw new UnexpectedValueException('Invalid Firebase token claims.');
        }

        return $claims;
    }

    private function decodeSigned(string $token): object
    {
        $keys = array_map(fn ($cert) => new Key($cert, 'RS256'), $this->certificates());
        JWT::$leeway = 60;

        return JWT::decode($token, $keys);
    }

    private function certificates(): array
    {
        $cached = Cache::get('firebase_certs');
        if (is_array($cached)) {
            return $cached;
        }

        $response = Http::connectTimeout(5)->timeout(8)->get(self::CERTS)->throw();
        preg_match('/max-age=(\d+)/', $response->header('Cache-Control'), $match);
        Cache::put('firebase_certs', $response->json(), (int) ($match[1] ?? 3600));

        return $response->json();
    }

    private function usesEmulator(): bool
    {
        return app()->environment('local', 'testing') && config('verify.firebase.auth_emulator');
    }

    /** The Firebase emulator issues unsigned tokens. Never reachable in production. */
    private function decodeUnsigned(string $token): object
    {
        $parts = explode('.', $token);
        $claims = count($parts) === 3 ? json_decode(JWT::urlsafeB64Decode($parts[1])) : null;

        return is_object($claims) ? $claims : throw new UnexpectedValueException('Malformed token.');
    }
}
