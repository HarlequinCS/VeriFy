<?php

namespace Tests\Unit;

use App\Services\LinkInspector;
use App\Services\Redactor;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class LinkInspectorTest extends TestCase
{
    public function test_extracts_links_without_punctuation_or_emails(): void
    {
        $this->assertSame(
            ['https://a.example.com/x', 'http://bit.ly/abc'],
            (new LinkInspector)->extract('See https://a.example.com/x. Or bit.ly/abc! Mail me@site.com ok.Thanks'),
        );
    }

    #[DataProvider('links')]
    public function test_scores_links(string $url, bool $risky): void
    {
        $score = array_sum(array_column((new LinkInspector)->inspect($url), 'score'));
        $this->assertSame($risky, $score >= 35, "Score was {$score}");
    }

    public static function links(): array
    {
        return [
            ['https://www.maybank2u.com.my/home', false],
            ['https://maybank2u.com.my.secure-login.example', true],
            ['https://www.hasil.gov.my', false],
            ['http://192.168.4.9/login', true],
            ['https://sh0pee-gift.example', true],
            ['https://www.google.com@evil.example/', true],
            ['https://files.example/bank.apk', true],
            ['https://myblog.example/dhlabs', false],
        ];
    }

    public function test_masks_personal_details_but_keeps_amounts(): void
    {
        $this->assertSame(
            'IC [ID_NUMBER], call [PHONE], bank [ACCOUNT], code [CODE], mail [EMAIL], pay RM250.00',
            (new Redactor)->redact('IC 010203-14-5678, call 012-345 6789, bank 1234567890123, code 482913, mail a@b.com, pay RM250.00'),
        );
    }
}
