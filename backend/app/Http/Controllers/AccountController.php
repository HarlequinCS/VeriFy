<?php

namespace App\Http\Controllers;

use App\Models\Profile;
use App\Models\Report;
use App\Models\Scan;
use App\Services\ScanHistory;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AccountController extends Controller
{
    /** Everything kept in MySQL. The app adds the history kept in Firestore. */
    public function export(Request $request): JsonResponse
    {
        $uid = $request->attributes->get('firebase_uid');

        return response()->json([
            'profile' => Profile::where('firebase_uid', $uid)->first(['name', 'avatar', 'quiz_best', 'created_at']),
            'reports' => Report::where('firebase_uid', $uid)->get(['scam_type', 'content', 'domain', 'created_at']),
            'checks' => Scan::where('firebase_uid', $uid)
                ->get(['source', 'verdict', 'score', 'scam_type', 'was_correct', 'created_at']),
        ]);
    }

    /** Removes the data. The login itself is deleted by the app or web page afterwards. */
    public function destroy(Request $request, ScanHistory $history): JsonResponse
    {
        // A stolen or forgotten session must not be enough to erase an account.
        if ($request->attributes->get('firebase_auth_time') < time() - 600) {
            return response()->json(['message' => __('Please enter your password again.')], 403);
        }

        $uid = $request->attributes->get('firebase_uid');
        if (! $history->deleteAll($uid, $request->bearerToken())) {
            return response()->json(['message' => __('Your data could not be deleted. Please try again.')], 503);
        }

        DB::transaction(function () use ($uid) {
            foreach ([Profile::class, Report::class, Scan::class] as $model) {
                $model::where('firebase_uid', $uid)->delete();
            }
        });

        return response()->json(['message' => __('Your data has been deleted.')]);
    }
}
