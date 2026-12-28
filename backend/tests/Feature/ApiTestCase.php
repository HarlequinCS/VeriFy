<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

abstract class ApiTestCase extends TestCase
{
    use RefreshDatabase;

    protected $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        config([
            'verify.firebase.project_id' => 'verify-test',
            'verify.firebase.auth_emulator' => '127.0.0.1:9099',
            'verify.firebase.firestore_emulator' => '127.0.0.1:8080',
            'verify.deepseek.key' => 'test',
            'verify.safe_browsing.key' => 'test',
        ]);
        Http::preventStrayRequests();
    }

    protected function token(string $uid = 'user1', array $claims = []): array
    {
        $payload = json_encode([
            'aud' => 'verify-test', 'iss' => 'https://securetoken.google.com/verify-test',
            'sub' => $uid, 'exp' => time() + 3600, 'auth_time' => time(), 'email_verified' => true, ...$claims,
        ]);
        $encode = fn ($v) => rtrim(strtr(base64_encode($v), '+/', '-_'), '=');

        return ['Authorization' => 'Bearer '.$encode('{"alg":"none"}').'.'.$encode($payload).'.'];
    }

    protected function fakeServices(int $score = 90, array $matches = [], ?string $ai = null): void
    {
        Http::fake([
            'api.deepseek.com/*' => Http::response(['choices' => [['message' => ['content' => $ai ?? json_encode([
                'risk_score' => $score, 'scam_type' => 'phishing', 'reasons' => ['AI reason'],
            ])]]]]),
            'safebrowsing.googleapis.com/*' => Http::response($matches ? ['matches' => $matches] : []),
            '127.0.0.1:8080/*' => Http::response(['name' => 'projects/x/documents/users/user1/scans/abc']),
        ]);
    }
}
