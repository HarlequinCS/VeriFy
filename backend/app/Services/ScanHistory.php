<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Throwable;

/**
 * Saves scans to Firestore with the signed-in user's own token, so Firestore's
 * security rules apply and the server needs no admin key.
 */
class ScanHistory
{
    public function save(string $uid, string $token, array $result): ?string
    {
        $url = $this->documents().'/users/'.rawurlencode($uid).'/scans';

        $list = fn (array $items) => ['arrayValue' => ['values' => array_map(fn ($v) => ['stringValue' => $v], $items)]];

        try {
            $name = Http::withToken($token)->connectTimeout(5)->timeout(8)->post($url, ['fields' => [
                'kind' => ['stringValue' => $result['kind']],
                'content' => ['stringValue' => $result['content']],
                'verdict' => ['stringValue' => $result['verdict']],
                'score' => ['integerValue' => (string) $result['score']],
                'scam_type' => ['stringValue' => $result['scam_type']],
                'reasons' => $list($result['reasons']),
                'advice' => $list($result['advice']),
                'partial' => ['booleanValue' => $result['partial']],
                'unavailable' => $list($result['unavailable']),
                'created_at' => ['timestampValue' => now()->utc()->format('Y-m-d\TH:i:s\Z')],
            ]])->throw()->json('name');

            return is_string($name) ? basename($name) : null;
        } catch (Throwable $e) {
            report($e);

            return null;
        }
    }

    public function deleteAll(string $uid, string $token): bool
    {
        $http = Http::withToken($token)->connectTimeout(5)->timeout(15);

        try {
            // Always read the first page again, because the previous one is gone.
            for ($page = 0; $page < 100; $page++) {
                $names = $http->get($this->documents().'/users/'.rawurlencode($uid).'/scans', [
                    'pageSize' => 300, 'mask.fieldPaths' => 'kind',
                ])->throw()->json('documents.*.name') ?? [];
                if ($names === []) {
                    return true;
                }
                $http->post($this->documents().':commit', [
                    'writes' => array_map(fn ($name) => ['delete' => $name], $names),
                ])->throw();
            }
        } catch (Throwable $e) {
            report($e);
        }

        return false;
    }

    private function documents(): string
    {
        $emulator = app()->environment('local', 'testing') ? config('verify.firebase.firestore_emulator') : null;

        return sprintf(
            '%s/v1/projects/%s/databases/(default)/documents',
            $emulator ? "http://{$emulator}" : 'https://firestore.googleapis.com',
            config('verify.firebase.project_id'),
        );
    }
}
