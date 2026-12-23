<?php

use App\Services\ScamAnalyzer;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('verify:evaluate {--rules-only : Skip DeepSeek and Safe Browsing}', function (ScamAnalyzer $analyzer) {
    if ($this->option('rules-only')) {
        config(['verify.deepseek.key' => null, 'verify.safe_browsing.key' => null]);
    } elseif (! config('verify.deepseek.key')) {
        $this->error('DEEPSEEK_API_KEY is empty. Add it to .env or use --rules-only.');

        return 1;
    }

    $samples = json_decode(file_get_contents(database_path('samples/messages.json')), true);
    $caught = $falseAlarms = $aiMissing = $linkCheckMissing = 0;
    $rows = [];
    foreach ($samples as $i => $sample) {
        $result = $analyzer->analyse('message', $sample['text']);
        $flagged = $result['verdict'] !== 'no_threats';
        $isScam = $sample['expected'] === 'scam';
        $caught += $isScam && $flagged;
        $falseAlarms += ! $isScam && $flagged;
        $aiMissing += in_array('AI analysis', $result['unavailable'], true);
        $linkCheckMissing += in_array('Google Safe Browsing', $result['unavailable'], true);
        $rows[] = [$i + 1, $sample['language'], $sample['expected'], $result['verdict'], $result['score'], $isScam === $flagged ? 'yes' : 'NO'];
    }

    $scams = count(array_filter($samples, fn ($s) => $s['expected'] === 'scam'));
    $genuine = count($samples) - $scams;
    $mode = $this->option('rules-only') ? 'in-house rules only' : 'rules and online services';
    $summary = [
        "Mode: {$mode}",
        "Scams flagged: {$caught}/{$scams}",
        "False alarms: {$falseAlarms}/{$genuine}",
        sprintf('Accuracy: %.1f%%', ($caught + $genuine - $falseAlarms) / count($samples) * 100),
        "Samples without an AI reply: {$aiMissing}",
        "Samples whose links were not checked by Safe Browsing: {$linkCheckMissing}",
    ];

    $headers = ['#', 'Language', 'Expected', 'Verdict', 'Score', 'Correct'];
    $line = fn (array $cells) => '| '.implode(' | ', $cells).' |';
    $file = base_path('../docs/test-results-'.($this->option('rules-only') ? 'rules' : 'full').'.md');
    file_put_contents($file, implode("\n", [
        '# Detection test results', '', ...array_map(fn ($s) => "- {$s}", $summary), '',
        'The samples were written for this project, not collected from real users.', '',
        $line($headers), $line(array_fill(0, 6, '---')), ...array_map($line, $rows), '',
    ]));

    $this->table($headers, array_filter($rows, fn ($r) => $r[5] === 'NO'));
    array_map($this->info(...), $summary);

    return 0;
})->purpose('Measure detection accuracy on the sample messages');
