<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Throwable;

class SafeBrowsingClient
{
    /**
     * @param  list<string>  $urls
     * @return bool|null True if any link is listed, null if the check couldn't run.
     */
    public function hasThreat(array $urls): ?bool
    {
        if (! config('verify.safe_browsing.key')) {
            return null;
        }

        try {
            $response = Http::withHeaders(['X-Goog-Api-Key' => config('verify.safe_browsing.key')])
                ->connectTimeout(5)
                ->timeout(8)
                ->post(config('verify.safe_browsing.url'), [
                    'client' => ['clientId' => 'verify-student-project', 'clientVersion' => '1.0'],
                    'threatInfo' => [
                        'threatTypes' => ['MALWARE', 'SOCIAL_ENGINEERING', 'UNWANTED_SOFTWARE'],
                        'platformTypes' => ['ANY_PLATFORM'],
                        'threatEntryTypes' => ['URL'],
                        'threatEntries' => array_map(fn ($url) => ['url' => $url], $urls),
                    ],
                ]);
        } catch (Throwable $e) {
            report($e);

            return null;
        }

        if ($response->failed()) {
            Log::warning('Safe Browsing check failed', ['status' => $response->status()]);

            return null;
        }

        return ! empty($response->json('matches'));
    }
}
