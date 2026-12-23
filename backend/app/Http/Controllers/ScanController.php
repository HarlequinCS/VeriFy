<?php

namespace App\Http\Controllers;

use App\Services\LinkInspector;
use App\Services\ScamAnalyzer;
use App\Services\ScanHistory;
use App\Services\ScanQuota;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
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
            throw ValidationException::withMessages(['url' => 'Enter a valid web link, such as https://example.com.']);
        }

        return $this->respond($request, 'url', $url, 'link');
    }

    public function limits(Request $request): JsonResponse
    {
        return response()->json($this->quota->remaining($request->attributes->get('firebase_uid')));
    }

    private function respond(Request $request, string $kind, string $content, string $quota): JsonResponse
    {
        $this->quota->use($request->attributes->get('firebase_uid'), $quota);
        $result = $this->analyzer->analyse($kind, $content);
        $id = $this->history->save(
            $request->attributes->get('firebase_uid'),
            $request->bearerToken(),
            $result,
        );

        return response()->json([...$result, 'id' => $id, 'saved' => $id !== null]);
    }
}
