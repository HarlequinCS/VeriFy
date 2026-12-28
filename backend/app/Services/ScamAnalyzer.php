<?php

namespace App\Services;

class ScamAnalyzer
{
    public function __construct(
        private LinkInspector $links,
        private Redactor $redactor,
        private RuleEngine $rules,
        private DeepSeekClient $ai,
        private SafeBrowsingClient $safeBrowsing,
    ) {}

    /** @param 'message'|'url' $kind */
    public function analyse(string $kind, string $content): array
    {
        $urls = $this->links->extract($content);
        $redacted = $this->redactor->redact($content);

        $rules = $this->rules->evaluate($kind === 'message' ? $content : '', $urls);
        $threat = $urls === [] ? false : $this->safeBrowsing->hasThreat($urls);
        // A listed link already settles the result, so don't spend AI tokens on it.
        $ai = $threat === true ? null : $this->ai->analyse($kind, $redacted);

        $score = $this->score($rules, $ai, $threat === true);
        $verdict = $this->verdict($score);

        $reasons = [...($ai['reasons'] ?? []), ...$rules['reasons']];
        if ($threat === true) {
            array_unshift($reasons, __('Google Safe Browsing lists a link here as dangerous.'));
        }

        $unavailable = [];
        if ($ai === null && $threat !== true) {
            $unavailable[] = __('AI analysis');
        }
        if ($threat === null) {
            $unavailable[] = 'Google Safe Browsing';
        }

        $type = $ai['type'] ?? 'other';
        $type = $verdict === 'no_threats' ? 'none' : ($type === 'none' ? 'other' : $type);

        return [
            'kind' => $kind,
            'content' => mb_substr($redacted, 0, 1000),
            'verdict' => $verdict,
            'score' => $score,
            'scam_type' => $type,
            'reasons' => array_slice(array_values(array_unique($reasons)), 0, 6),
            'advice' => $this->advice($type),
            'partial' => $unavailable !== [],
            'unavailable' => $unavailable,
        ];
    }

    private function score(array $rules, ?array $ai, bool $threat): int
    {
        if ($threat) {
            return 100;
        }

        $score = $rules['score'];
        if ($ai !== null) {
            $score = max((int) round($ai['score'] * 0.7 + $rules['score'] * 0.3), $ai['score'] - 15);
            // Strong rule matches stay suspicious even if a message talks the AI round.
            if ($rules['score'] >= 70) {
                $score = max($score, 40);
            }
        }

        return $rules['reported'] ? max($score, 75) : $score;
    }

    private function verdict(int $score): string
    {
        return match (true) {
            $score >= config('verify.thresholds.scam') => 'scam',
            $score >= config('verify.thresholds.suspicious') => 'suspicious',
            default => 'no_threats',
        };
    }

    /** @return list<string> */
    private function advice(string $type): array
    {
        if ($type === 'none') {
            return [__('Stay careful: no checker can guarantee that something is safe.')];
        }

        $first = match ($type) {
            'phishing' => 'Never share a password, TAC or OTP with anyone, including bank staff.',
            'impersonation' => 'Contact the person or organisation using a number you already trust.',
            'parcel' => "Check the tracking number in the courier's official app or website.",
            'prize' => 'Ignore prizes from contests you never entered.',
            'job' => 'Never pay a deposit or fee to get a job.',
            'loan' => 'Never pay a fee before receiving a loan.',
            'investment' => "Check the company on the Securities Commission Malaysia's website.",
            'family_emergency' => 'Call your family member on their old number before doing anything.',
            'malicious_app' => 'Only install apps from the Play Store.',
            default => 'Contact the organisation using the number on its official website.',
        };

        return [
            __($first),
            __("Don't open the link, reply or send money."),
            __('If you have already paid, call your bank and the National Scam Response Centre at 997.'),
        ];
    }
}
