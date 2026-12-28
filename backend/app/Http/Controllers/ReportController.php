<?php

namespace App\Http\Controllers;

use App\Models\Report;
use App\Services\LinkInspector;
use App\Services\Redactor;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ReportController extends Controller
{
    public function store(Request $request, LinkInspector $links, Redactor $redactor): JsonResponse
    {
        $data = $request->validate([
            'content' => ['required', 'string', 'max:5000'],
            'scam_type' => ['required', Rule::in(array_diff(config('verify.scam_types'), ['none']))],
        ]);

        // Official sites and link shorteners are shared by many people, so never flag them.
        $domain = collect($links->extract($data['content']))
            ->map(fn ($url) => $links->host($url))
            ->first(fn ($host) => $host && strlen($host) <= 255
                && ! $links->isOfficial($host) && ! $links->isShortener($host));

        $content = $redactor->redact($data['content']);
        $report = Report::firstOrCreate(
            [
                'firebase_uid' => $request->attributes->get('firebase_uid'),
                'content_hash' => hash('sha256', $content),
            ],
            ['scam_type' => $data['scam_type'], 'content' => $content, 'domain' => $domain],
        );

        return response()->json(
            ['message' => $report->wasRecentlyCreated ? __('Report received.') : __('You have already reported this.')],
            $report->wasRecentlyCreated ? 201 : 200,
        );
    }

    public function trending(): JsonResponse
    {
        $recent = fn () => Report::where('created_at', '>=', now()->subDays(30));

        return response()->json([
            'types' => $recent()->selectRaw('scam_type, count(*) as total')
                ->groupBy('scam_type')->orderByDesc('total')->limit(10)->get()
                ->map(fn ($row) => ['scam_type' => $row->scam_type, 'total' => (int) $row->total]),
            'domains' => $recent()->whereNotNull('domain')
                ->selectRaw('domain, count(distinct firebase_uid) as total')
                ->groupBy('domain')
                ->havingRaw('count(distinct firebase_uid) >= ?', [config('verify.report_threshold')])
                ->orderByDesc('total')->limit(10)->get()
                ->map(fn ($row) => ['domain' => $row->domain, 'total' => (int) $row->total]),
        ]);
    }
}
