<?php

namespace App\Services;

/** Finds links and examines their text. It never opens them. */
class LinkInspector
{
    private const MAX_LINKS = 10;

    /** @return list<string> */
    public function extract(string $text): array
    {
        // Bare domains need a known-looking ending so "ok.Thanks" isn't a link.
        preg_match_all(
            '~\bhttps?://[^\s<>"\']+|(?<![@\w.-])(?:[a-z0-9-]+\.)+(?:com|net|org|my|co|ly|gl|gd|gy|cc|id|at|info|online|site|shop|app|xyz|top|click|icu|buzz|cyou|cfd|sbs|rest|vip|loan|win)\b(?:/[^\s<>"\']*)?~iu',
            $text,
            $matches,
        );

        $links = [];
        foreach ($matches[0] as $match) {
            $url = $this->normalise($match);
            if ($url !== null) {
                $links[$url] = true;
            }
        }

        return array_slice(array_keys($links), 0, self::MAX_LINKS);
    }

    public function normalise(string $input): ?string
    {
        $url = rtrim(trim($input), '.,;:!?)]}');
        if (! preg_match('~^[a-z][a-z0-9+.-]*://~i', $url)) {
            $url = 'http://'.$url;
        }
        if (! preg_match('~^https?://~i', $url) || preg_match('/\s/', $url)) {
            return null;
        }
        $host = $this->host($url);

        return $host !== null && (str_contains($host, '.')) ? $url : null;
    }

    public function host(string $url): ?string
    {
        $host = parse_url($url, PHP_URL_HOST);
        if (! is_string($host) || $host === '') {
            return null;
        }

        return preg_replace('/^www\./', '', rtrim(mb_strtolower($host), '.'));
    }

    public function isOfficial(string $host): bool
    {
        return $this->matches($host, config('verify.official_domains'));
    }

    public function isShortener(string $host): bool
    {
        return $this->matches($host, config('verify.shorteners'));
    }

    /** @return list<array{score: int, reason: string}> */
    public function inspect(string $url): array
    {
        $host = $this->host($url);
        if ($host === null) {
            return [];
        }

        $findings = [];
        $add = function (int $score, string $reason, array $values = []) use (&$findings): void {
            $findings[] = ['score' => $score, 'reason' => __($reason, $values)];
        };

        if (parse_url($url, PHP_URL_USER) !== null) {
            $add(40, 'The link hides its real address behind an @ sign.');
        }
        if ($this->isOfficial($host)) {
            return $findings;
        }
        if ($this->isShortener($host)) {
            $add(25, 'The shortened link (:host) hides where it really goes.', ['host' => $host]);
        }
        if (filter_var($host, FILTER_VALIDATE_IP)) {
            $add(40, 'The link uses a raw IP address instead of a website name.');
        }
        if (str_contains($host, 'xn--') || preg_match('/[^\x00-\x7F]/', $host)) {
            $add(40, 'The website name uses look-alike characters.');
        }
        if ($brand = $this->imitatedBrand($host)) {
            $add(45, 'The website (:host) uses the name ":brand" but isn\'t its known official site.', ['host' => $host, 'brand' => $brand]);
        }
        $ending = strrchr($host, '.') ?: '';
        if (in_array(ltrim($ending, '.'), config('verify.risky_tlds'), true)) {
            $add(20, 'Website names ending in ":ending" are common in scam links.', ['ending' => $ending]);
        }
        if (preg_match('/\.apk$/i', (string) parse_url($url, PHP_URL_PATH))) {
            $add(50, 'The link downloads an Android app from outside the Play Store.');
        }
        if (stripos($url, 'http://') === 0) {
            $add(5, 'The link does not use a secure (HTTPS) connection.');
        }

        return $findings;
    }

    private function imitatedBrand(string $host): ?string
    {
        // Compare whole name parts for short brands so "dhl" can't match inside another word.
        $plain = strtr($host, ['0' => 'o', '1' => 'l', '3' => 'e', '5' => 's']);
        $parts = preg_split('/[.-]/', $plain);
        $joined = str_replace(['-', '.'], '', $plain);

        foreach (config('verify.brands') as $brand) {
            if (strlen($brand) <= 5 ? in_array($brand, $parts, true) : str_contains($joined, $brand)) {
                return $brand;
            }
        }

        return null;
    }

    private function matches(string $host, array $domains): bool
    {
        foreach ($domains as $domain) {
            if ($host === $domain || str_ends_with($host, '.'.$domain)) {
                return true;
            }
        }

        return false;
    }
}
