<?php

namespace Tests\Feature;

use App\Models\Profile;
use App\Models\Report;
use App\Models\ScamPattern;
use App\Models\Scan;
use Illuminate\Support\Facades\Http;
use PHPUnit\Framework\Attributes\DataProvider;

class AccountTest extends ApiTestCase
{
    public function test_profile_can_be_read_and_changed(): void
    {
        $this->getJson('/api/profile')->assertUnauthorized();
        $this->getJson('/api/profile', $this->token())->assertOk()
            ->assertExactJson(['name' => null, 'avatar' => 'shield', 'quiz_best' => null, 'reports' => 0]);
        $this->assertDatabaseCount('profiles', 0);

        $this->putJson('/api/profile', ['name' => 'Aina', 'avatar' => 'cat'], $this->token())->assertOk();
        $this->getJson('/api/profile', $this->token())->assertJson(['name' => 'Aina', 'avatar' => 'cat']);
        $this->getJson('/api/profile', $this->token('b'))->assertJson(['name' => null]);

        $this->putJson('/api/profile', ['name' => 'Aina', 'avatar' => 'x'], $this->token())->assertUnprocessable();
        $this->putJson('/api/profile', ['name' => str_repeat('a', 51), 'avatar' => 'cat'], $this->token())->assertUnprocessable();
    }

    public function test_only_the_best_quiz_score_is_kept(): void
    {
        foreach ([60, 90, 40] as $percent) {
            $this->putJson('/api/profile/quiz', ['percent' => $percent], $this->token())->assertOk();
        }
        $this->getJson('/api/profile', $this->token())->assertJson(['quiz_best' => 90]);
        $this->putJson('/api/profile/quiz', ['percent' => 101], $this->token())->assertUnprocessable();
    }

    public function test_unverified_email_cannot_check_or_report(): void
    {
        $token = $this->token('user1', ['email_verified' => false]);
        $this->postJson('/api/scan/message', ['text' => 'hi'], $token)->assertForbidden()
            ->assertJson(['code' => 'email_unverified']);
        $this->postJson('/api/reports', ['content' => 'x', 'scam_type' => 'other'], $token)->assertForbidden();
        Http::assertNothingSent();
        $this->getJson('/api/scan/limits', $token)->assertJsonPath('message.remaining', 10);

        config(['verify.require_verified_email' => false]);
        $this->fakeServices(0);
        $this->postJson('/api/scan/message', ['text' => 'hi'], $token)->assertOk();
    }

    public function test_outcome_is_stored_without_text_and_can_be_rated_by_its_owner(): void
    {
        $this->fakeServices(90);
        $this->postJson('/api/scan/message', ['text' => 'Unique words', 'source' => 'image'], $this->token())->assertOk();
        $scan = Scan::sole();
        $this->assertSame(['image', 'scam', 'abc', null], [$scan->source, $scan->verdict, $scan->history_id, $scan->was_correct]);
        $this->assertStringNotContainsString('Unique words', json_encode($scan->getAttributes()));

        $this->postJson('/api/scan/abc/feedback', ['correct' => true], $this->token('other'))->assertNotFound();
        $this->postJson('/api/scan/abc/feedback', ['correct' => false], $this->token())->assertOk();
        $this->assertFalse($scan->fresh()->was_correct);
    }

    public function test_answers_follow_the_chosen_language(): void
    {
        $this->fakeServices(90);
        $malay = [...$this->token(), 'Accept-Language' => 'ms'];
        $this->postJson('/api/scan/message', ['text' => 'URGENT send your OTP'], $malay)
            ->assertSee('Ia mendesak anda supaya bertindak segera.')
            ->assertSee('Jangan buka pautan, membalas atau menghantar wang.');
        Http::assertSent(fn ($r) => str_contains($r->url(), 'deepseek') && str_contains($r->body(), 'plain Malay'));

        $this->postJson('/api/scan/message', ['text' => 'URGENT send your OTP'], $this->token())
            ->assertSee('It pressures you to act quickly.');
    }

    public function test_every_rule_reason_has_a_malay_translation(): void
    {
        $malay = json_decode(file_get_contents(lang_path('ms.json')), true);
        foreach (ScamPattern::pluck('reason') as $reason) {
            $this->assertArrayHasKey($reason, $malay);
        }
    }

    public function test_export_contains_only_my_data(): void
    {
        Report::create(['firebase_uid' => 'other', 'scam_type' => 'job', 'content' => 'secret', 'content_hash' => 'x']);
        Report::create(['firebase_uid' => 'user1', 'scam_type' => 'job', 'content' => 'mine', 'content_hash' => 'y']);

        $this->getJson('/api/account/export', $this->token())->assertOk()
            ->assertJsonCount(1, 'reports')->assertSee('mine')->assertDontSee('secret')->assertDontSee('firebase_uid');
    }

    private function seedAccounts(): void
    {
        foreach (['user1', 'other'] as $uid) {
            Profile::create(['firebase_uid' => $uid]);
            Report::create(['firebase_uid' => $uid, 'scam_type' => 'job', 'content' => 'x', 'content_hash' => 'x']);
            Scan::create(['firebase_uid' => $uid, 'source' => 'link', 'verdict' => 'scam', 'score' => 90, 'scam_type' => 'job', 'partial' => false]);
        }
    }

    public function test_deleting_an_account_removes_only_its_data(): void
    {
        $this->seedAccounts();
        Http::fakeSequence('127.0.0.1:8080/*')
            ->push(['documents' => [['name' => 'projects/x/databases/(default)/documents/users/user1/scans/a']]])
            ->push([])
            ->push([]);

        $this->deleteJson('/api/account', [], $this->token())->assertOk();

        Http::assertSent(fn ($r) => str_ends_with($r->url(), ':commit')
            && $r['writes'] === [['delete' => 'projects/x/databases/(default)/documents/users/user1/scans/a']]);
        foreach ([Profile::class, Report::class, Scan::class] as $model) {
            $this->assertSame(['other'], $model::pluck('firebase_uid')->all());
        }
    }

    public function test_deleting_needs_a_recent_login_and_a_working_history_service(): void
    {
        $this->seedAccounts();
        $this->deleteJson('/api/account', [], $this->token('user1', ['auth_time' => time() - 700]))->assertForbidden();
        Http::assertNothingSent();

        Http::fake(['*' => Http::response('', 500)]);
        $this->deleteJson('/api/account', [], $this->token())->assertStatus(503);
        $this->assertDatabaseCount('profiles', 2);
    }

    public function test_a_new_account_with_the_same_mailbox_keeps_its_used_checks(): void
    {
        $this->fakeServices(0);
        $this->postJson('/api/scan/message', ['text' => 'hi'], $this->token('a', ['email' => 'Some.One@gmail.com']))->assertOk();
        foreach (['someone@gmail.com' => 9, 'someone+2@gmail.com' => 9, 'other@gmail.com' => 10, 'some.one@example.com' => 10] as $email => $left) {
            $this->getJson('/api/scan/limits', $this->token('b', ['email' => $email]))->assertJsonPath('message.remaining', $left);
        }
    }

    public function test_paid_ai_requests_have_a_total_daily_limit(): void
    {
        config(['verify.daily_ai_limit' => 1]);
        $this->fakeServices(90);
        $this->postJson('/api/scan/message', ['text' => 'one'], $this->token('a'))->assertJson(['partial' => false]);
        $this->postJson('/api/scan/message', ['text' => 'two'], $this->token('b'))->assertOk()->assertJson(['partial' => true]);
        $this->assertCount(1, Http::recorded(fn ($r) => str_contains($r->url(), 'deepseek')));
    }

    public function test_one_account_cannot_flood_the_api(): void
    {
        config(['verify.requests_per_minute' => 3]);
        for ($i = 0; $i < 3; $i++) {
            $this->getJson('/api/profile', $this->token('a'))->assertOk();
        }
        $this->getJson('/api/profile', $this->token('a'))->assertTooManyRequests();
        $this->getJson('/api/profile', $this->token('b'))->assertOk();
    }

    public function test_pages_are_protected_and_other_websites_cannot_read_the_api(): void
    {
        $page = $this->get('/delete-account')->assertHeader('X-Frame-Options', 'DENY')->assertHeaderMissing('Set-Cookie');
        $this->assertStringContainsString("frame-ancestors 'none'", $page->headers->get('Content-Security-Policy'));
        $this->get('/api/health', ['Origin' => 'https://evil.example'])->assertHeaderMissing('Access-Control-Allow-Origin');
    }

    #[DataProvider('pages')]
    public function test_public_pages_open_in_both_languages(string $path, string $english, string $malay): void
    {
        $this->get($path)->assertOk()->assertSee($english)->assertSee('lang="en"', false);
        $this->get($path.'?lang=ms')->assertOk()->assertSee($malay)->assertSee('lang="ms"', false);
    }

    public static function pages(): array
    {
        return [
            ['/', 'Check before you trust it', 'Semak sebelum anda percaya'],
            ['/privacy', 'What we keep', 'Apa yang kami simpan'],
            ['/terms', 'Not an emergency service', 'Bukan perkhidmatan kecemasan'],
            ['/delete-account', 'Delete your VeriFy account', 'Padam akaun VeriFy anda'],
        ];
    }

    public function test_deletion_form_needs_the_web_key(): void
    {
        config(['verify.firebase.web_api_key' => null]);
        $this->get('/delete-account')->assertDontSee('<form', false);
        config(['verify.firebase.web_api_key' => 'public-key']);
        $this->get('/delete-account')->assertSee('<form', false)->assertSee('public-key');
    }
}
