<?php

namespace App\Http\Controllers;

use App\Models\Scan;
use App\Services\LinkInspector;
use App\Services\ScamAnalyzer;
use App\Services\ScanHistory;
use App\Services\ScanQuota;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Validation\ValidationException;

class ScanController extends Controller
{
    public function __construct(private ScamAnalyzer $analyzer, private ScanHistory $history, private ScanQuota $quota) {}

    public function message(Request $request): JsonResponse
    {
        $data = $request->validate([
            'text' => ['required', 'string', 'max:5000'],
            'source' => ['sometimes', 'in:text,image'],
        ]);

        $quota = ($data['source'] ?? 'text') === 'image' ? 'image' : 'message';

        return $this->respond($request, 'message', $data['text'], $quota);
    }

    public function url(Request $request, LinkInspector $links): JsonResponse
    {
        $data = $request->validate(['url' => ['required', 'string', 'max:2048']]);
        $url = $links->normalise($data['url']);
        if ($url === null) {
            throw ValidationException::withMessages(['url' => __('Enter a valid web link, such as https://example.com.')]);
        }

        return $this->respond($request, 'url', $url, 'link');
    }

    public function limits(Request $request): JsonResponse
    {
        return response()->json($this->quota->remaining($request->attributes->get('quota_id')));
    }

    public function feedback(Request $request, string $historyId): JsonResponse
    {
        $data = $request->validate(['correct' => ['required', 'boolean']]);
        $scan = Scan::where('firebase_uid', $request->attributes->get('firebase_uid'))
            ->where('history_id', $historyId)
            ->first();
        if ($scan === null) {
            return response()->json(['message' => __('This check is too old to rate.')], 404);
        }
        $scan->update(['was_correct' => $data['correct']]);

        return response()->json(['message' => __('Thank you for your feedback.')]);
    }

    private function respond(Request $request, string $kind, string $content, string $quota): JsonResponse
    {
        $uid = $request->attributes->get('firebase_uid');
        $this->quota->use($request->attributes->get('quota_id'), $quota);
        $result = $this->analyzer->analyse($kind, $content);
        $id = $this->history->save($uid, $request->bearerToken(), $result);
        Scan::create([
            'firebase_uid' => $uid,
            'history_id' => $id,
            'source' => $quota,
            ...Arr::only($result, ['verdict', 'score', 'scam_type', 'partial']),
        ]);

        return response()->json([...$result, 'id' => $id, 'saved' => $id !== null]);
    }
}
