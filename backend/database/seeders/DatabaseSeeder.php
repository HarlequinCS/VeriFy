<?php

namespace Database\Seeders;

use App\Models\ScamPattern;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $patterns = [
            ['share_code', '(?:send|give|share|forward|reply with|hantar|beri|bagi|kongsi)\b.{0,30}\b(?:otp|tac|pin|code|kod|password|kata laluan)', 45, 'It asks you to share a security code or password.'],
            ['never_share', '(?:do not|don.?t|never|jangan)\b.{0,15}\b(?:share|give|disclose|reveal|kongsi|dedah\w*|beri\w*)', -50, 'It warns against sharing codes.'],
            ['account_threat', '(?:account|akaun|card|kad)\b.{0,40}\b(?:suspend\w*|block\w*|lock\w*|frozen|terminated|disekat|digantung|dibekukan)', 25, 'It threatens to block your account.'],
            ['urgency', '\b(?:urgent|immediately|within \d+ (?:hours?|minutes?)|final notice|act now|segera|dalam (?:masa )?\d+ (?:jam|minit))\b', 15, 'It pressures you to act quickly.'],
            ['prize', '(?:congratulations|tahniah|you.{0,10} won|anda.{0,20}(?:menang|memenangi)|claim your (?:prize|reward)|tebus hadiah)', 30, 'It promises a prize or reward.'],
            ['parcel_fee', '(?:parcel|package|bungkusan|parsel)\b.{0,80}\b(?:fee|pay|customs|bayar\w*|caj|kastam)', 30, 'It asks for payment to release a parcel.'],
            ['easy_job', '(?:part.?time|kerja sambilan|work from home|kerja dari rumah)\b.{0,80}(?:RM\s?\d+|\d+\s?ringgit)', 35, 'It offers unusually easy money for a job.'],
            ['investment', '(?:guaranteed|dijamin)\b.{0,30}\b(?:returns?|profits?|untung|pulangan)|(?:returns?|untung|pulangan)\b.{0,20}\b\d{2,}\s?%', 40, 'It promises guaranteed or unrealistic profits.'],
            ['authority', '\b(?:pdrm|lhdn|polis|police|mahkamah|court|bank negara)\b.{0,80}\b(?:arrest|warrant|waran|tangkap|money laundering|pengubahan wang)', 40, 'It uses the name of an authority to frighten you.'],
            ['loan', '(?:loan|pinjaman)\b.{0,60}\b(?:no documents?|without documents?|tanpa dokumen|tanpa penjamin|blacklist\w*|instant approval|lulus segera)', 35, 'It offers a loan without normal checks.'],
            ['new_number', '(?:new number|nombor baru|no\.? baru)\b.{0,120}\b(?:transfer|bank in|pinjam|lend|money|duit)', 40, 'It claims a new number and asks for money.'],
            ['install_app', '(?:install|download|muat turun|pasang)\b.{0,40}\bapk\b', 45, 'It asks you to install an app from outside the Play Store.'],
            ['upfront_payment', '(?:deposit|processing fee|yuran proses|advance payment|bayaran pendahuluan)\b.{0,60}\b(?:first|before|dahulu|sebelum|to release)', 25, 'It asks for money upfront.'],
        ];

        foreach ($patterns as [$code, $regex, $weight, $reason]) {
            ScamPattern::updateOrCreate(['code' => $code], compact('regex', 'weight', 'reason'));
        }
    }
}
