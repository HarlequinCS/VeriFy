<?php

namespace App\Services;

/** Masks personal details before text is stored or sent to another service. */
class Redactor
{
    private const RULES = [
        '/[\w.+-]+@[\w-]+(?:\.[\w-]+)+/u' => '[EMAIL]',
        '/(?<!\d)\d{6}[- ]?\d{2}[- ]?\d{4}(?!\d)/' => '[ID_NUMBER]',
        '/(?<!\d)(?:\+?60|0)[- ]?1\d(?:[- ]?\d){7,8}(?!\d)/' => '[PHONE]',
        '/(?<!\d)\d(?:[- ]?\d){9,18}(?!\d)/' => '[ACCOUNT]',
        '/(?<!RM )(?<![\w.,-])\d{6}(?![\d,.]\d|\d)/i' => '[CODE]',
    ];

    public function redact(string $text): string
    {
        return preg_replace(array_keys(self::RULES), array_values(self::RULES), $text) ?? '';
    }
}
