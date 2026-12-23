<?php

namespace App\Services;

use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Support\Facades\RateLimiter;

/** Daily limits per account, reset at midnight Malaysian time. */
class ScanQuota
{
    /** @param 'message'|'link'|'image' $type */
    public function use(string $uid, string $type): void
    {
        $limit = config("verify.daily_scan_limits.{$type}");
        $now = now('Asia/Kuala_Lumpur');
        $key = implode(':', ['scan', $type, $uid, $now->toDateString()]);

        // Count before checking, so simultaneous requests can't slip past the limit.
        $used = RateLimiter::increment($key, (int) $now->diffInSeconds($now->copy()->endOfDay()) + 60);

        if ($used > $limit) {
            throw new HttpResponseException(response()->json([
                'message' => "You have used today's {$limit} {$type} checks. Please try again tomorrow.",
            ], 429));
        }
    }
}
