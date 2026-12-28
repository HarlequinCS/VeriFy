<?php

namespace App\Services;

use App\Models\Report;
use App\Models\ScamPattern;

/** VeriFy's own checks: wording patterns, link structure and community reports. */
class RuleEngine
{
    public function __construct(private LinkInspector $links) {}

    /**
     * @param  list<string>  $urls
     * @return array{score: int, reasons: list<string>, reported: bool}
     */
    public function evaluate(string $text, array $urls): array
    {
        $score = 0;
        $reasons = [];

        foreach (ScamPattern::all() as $pattern) {
            if (preg_match('~'.$pattern->regex.'~iu', $text) === 1) {
                $score += $pattern->weight;
                if ($pattern->weight > 0) {
                    $reasons[] = __($pattern->reason);
                }
            }
        }

        $worstLink = 0;
        $reported = false;
        foreach ($urls as $url) {
            $findings = $this->links->inspect($url);
            $worstLink = max($worstLink, array_sum(array_column($findings, 'score')));
            array_push($reasons, ...array_column($findings, 'reason'));

            $host = $this->links->host($url);
            if ($host !== null && Report::isDomainFlagged($host)) {
                $reported = true;
                $reasons[] = __('Several VeriFy users have reported :host.', ['host' => $host]);
            }
        }

        return [
            'score' => max(0, min(100, $score + $worstLink)),
            'reasons' => array_values(array_unique($reasons)),
            'reported' => $reported,
        ];
    }
}
