<?php

namespace App\Services;

use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Support\Facades\RateLimiter;

/** Daily limits per account, reset at midnight Malaysian time. */
class ScanQuota
{
    /** @param 'message'|'link'|'image' $type */
    public function use(string $account, string $type): void
    {
        $limit = config("verify.daily_scan_limits.{$type}");
        $now = now('Asia/Kuala_Lumpur');
        $key = $this->key($account, $type);

        // Count before checking, so simultaneous requests can't slip past the limit.
        $used = RateLimiter::increment($key, (int) $now->diffInSeconds($now->copy()->endOfDay()) + 60);

        if ($used > $limit) {
            throw new HttpResponseException(response()->json([
                'message' => __("You have used today's :limit :type checks. Please try again tomorrow.", [
                    'limit' => $limit, 'type' => __("{$type}"),
                ]),
            ], 429));
        }
    }

    /** @return array<string, array{limit: int, remaining: int}> */
    public function remaining(string $account): array
    {
        return collect(config('verify.daily_scan_limits'))->map(fn (int $limit, string $type) => [
            'limit' => $limit,
            'remaining' => max(0, $limit - (int) RateLimiter::attempts($this->key($account, $type))),
        ])->all();
    }

    private function key(string $account, string $type): string
    {
        return implode(':', ['scan', $type, $account, now('Asia/Kuala_Lumpur')->toDateString()]);
    }
}
