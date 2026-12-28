import 'package:flutter/material.dart';

/// English first, then Malay.
typedef Words = (String, String);

class Guide {
  const Guide(this.icon, this.title, this.how, this.signs, this.action);

  final IconData icon;
  final Words title;
  final Words how;
  final List<Words> signs;
  final Words action;
}

const guides = [
  Guide(
    Icons.local_shipping_outlined,
    ('Parcel scams', 'Scam bungkusan'),
    (
      'A message says your parcel is stuck and asks for a small fee. The link '
          'copies a courier website to steal your card details.',
      'Mesej mengatakan bungkusan anda tersekat dan meminta bayaran kecil. '
          'Pautan itu meniru laman kurier untuk mencuri butiran kad anda.',
    ),
    [
      (
        "You weren't expecting a parcel",
        'Anda tidak menunggu sebarang bungkusan',
      ),
      (
        "The website isn't the courier's official one",
        'Laman web itu bukan laman rasmi kurier',
      ),
      (
        'It asks for card details for a small fee',
        'Ia meminta butiran kad untuk bayaran kecil',
      ),
    ],
    (
      "Type the tracking number into the courier's official app yourself.",
      'Taip sendiri nombor penjejakan dalam aplikasi rasmi kurier.',
    ),
  ),
  Guide(
    Icons.local_police_outlined,
    (
      'Fake officer calls (Macau scams)',
      'Panggilan pegawai palsu (Macau scam)',
    ),
    (
      'Someone claims to be from the police, court, LHDN or your bank. They '
          'say you are in trouble and must move your money to a "safe" account.',
      'Seseorang mengaku daripada polis, mahkamah, LHDN atau bank anda. Mereka '
          'berkata anda ada masalah dan perlu memindahkan wang ke akaun '
          '"selamat".',
    ),
    [
      (
        'They threaten arrest or a frozen account',
        'Mereka mengugut tangkapan atau akaun dibekukan',
      ),
      (
        'They tell you to keep the call secret',
        'Mereka menyuruh anda merahsiakan panggilan itu',
      ),
      (
        'They want money moved or a TAC code',
        'Mereka mahu wang dipindahkan atau kod TAC',
      ),
    ],
    (
      'Hang up. Call the organisation using the number on its official website.',
      'Letakkan telefon. Hubungi organisasi itu melalui nombor di laman web '
          'rasminya.',
    ),
  ),
  Guide(
    Icons.work_outline,
    ('Job and task scams', 'Scam kerja dan tugasan'),
    (
      'You are paid small amounts for easy online tasks. Then you must "top up" '
          'your own money to unlock bigger pay, and it never comes back.',
      'Anda dibayar sedikit untuk tugasan mudah dalam talian. Kemudian anda '
          'perlu "tambah nilai" wang sendiri untuk bayaran lebih besar, dan '
          'wang itu hilang.',
    ),
    [
      ('High pay for very little work', 'Gaji tinggi untuk kerja yang mudah'),
      (
        'Hiring only through WhatsApp or Telegram',
        'Pengambilan hanya melalui WhatsApp atau Telegram',
      ),
      ('You must pay before you are paid', 'Anda perlu bayar sebelum dibayar'),
    ],
    (
      'Real employers never ask you to pay. Stop and leave the group.',
      'Majikan sebenar tidak meminta bayaran. Berhenti dan keluar daripada '
          'kumpulan itu.',
    ),
  ),
  Guide(
    Icons.trending_up_rounded,
    ('Investment scams', 'Scam pelaburan'),
    (
      'An advert or online friend promises guaranteed profit. The app shows '
          'fake gains, but you must pay more to withdraw.',
      'Iklan atau kenalan dalam talian menjanjikan keuntungan terjamin. '
          'Aplikasi menunjukkan untung palsu, tetapi anda perlu bayar lagi '
          'untuk mengeluarkan wang.',
    ),
    [
      (
        'Guaranteed or very high returns',
        'Pulangan dijamin atau terlalu tinggi',
      ),
      (
        'Pressure to invest before a deadline',
        'Desakan untuk melabur sebelum tarikh akhir',
      ),
      (
        "Money goes to a person's bank account",
        'Wang dihantar ke akaun bank individu',
      ),
    ],
    (
      "Check the company on the Securities Commission Malaysia's website first.",
      'Semak syarikat itu di laman web Suruhanjaya Sekuriti Malaysia dahulu.',
    ),
  ),
  Guide(
    Icons.family_restroom_rounded,
    ('"I have a new number"', '"Ini nombor baharu saya"'),
    (
      'Someone pretends to be your child, friend or boss with a new number, '
          'then urgently needs money.',
      'Seseorang menyamar sebagai anak, kawan atau majikan anda dengan nombor '
          'baharu, kemudian memerlukan wang dengan segera.',
    ),
    [
      ('A new number with a familiar photo', 'Nombor baharu dengan foto biasa'),
      (
        "They can't talk on the phone",
        'Mereka tidak boleh bercakap melalui telefon',
      ),
      (
        "The bank account has someone else's name",
        'Akaun bank itu atas nama orang lain',
      ),
    ],
    (
      'Call the person on their old number before sending anything.',
      'Hubungi orang itu di nombor lamanya sebelum menghantar apa-apa.',
    ),
  ),
  Guide(
    Icons.android_rounded,
    ('Harmful app files (APK)', 'Fail aplikasi berbahaya (APK)'),
    (
      'You are sent an app file for a wedding invitation, cleaning service or '
          'summons. Once installed, it can read your SMS codes and empty your '
          'bank account.',
      'Anda dihantar fail aplikasi untuk jemputan kahwin, khidmat pembersihan '
          'atau saman. Selepas dipasang, ia boleh membaca kod SMS dan '
          'mengosongkan akaun bank anda.',
    ),
    [
      (
        'A file ending in .apk arrives in a chat',
        'Fail berakhir dengan .apk dihantar dalam sembang',
      ),
      (
        'It asks to read SMS or use Accessibility',
        'Ia meminta akses SMS atau Kebolehcapaian',
      ),
      (
        'It asks you to log in to your bank inside the app',
        'Ia meminta anda log masuk ke bank dalam aplikasi itu',
      ),
    ],
    (
      "Don't install it. If you did, turn off internet and call your bank.",
      'Jangan pasang. Jika sudah, matikan internet dan hubungi bank anda.',
    ),
  ),
  Guide(
    Icons.account_balance_outlined,
    ('Loan scams', 'Scam pinjaman'),
    (
      'A lender approves you instantly, then asks for a processing fee, '
          'insurance or deposit before releasing the loan.',
      'Pemberi pinjaman meluluskan anda serta-merta, kemudian meminta yuran '
          'proses, insurans atau deposit sebelum melepaskan pinjaman.',
    ),
    [
      ('No documents or credit check', 'Tiada dokumen atau semakan kredit'),
      ('Fees before you get the money', 'Yuran sebelum anda menerima wang'),
      (
        'They ask for your ATM card or PIN',
        'Mereka meminta kad ATM atau PIN anda',
      ),
    ],
    (
      'Never pay to receive a loan. Use a licensed bank or lender.',
      'Jangan bayar untuk mendapat pinjaman. Gunakan bank atau pemberi '
          'pinjaman berlesen.',
    ),
  ),
  Guide(
    Icons.link_rounded,
    ('How to read a link', 'Cara membaca pautan'),
    (
      'Look at the words just before the first single slash. In '
          'maybank2u.com.my.login-bank.xyz the real website is login-bank.xyz.',
      'Lihat perkataan sebelum garis miring tunggal yang pertama. Dalam '
          'maybank2u.com.my.login-bank.xyz, laman sebenar ialah login-bank.xyz.',
    ),
    [
      (
        'Extra words around a brand name',
        'Perkataan tambahan di sekeliling nama jenama',
      ),
      (
        'Endings like .xyz, .top or .click',
        'Akhiran seperti .xyz, .top atau .click',
      ),
      (
        'Letters swapped for numbers, like sh0pee',
        'Huruf digantikan nombor, seperti sh0pee',
      ),
    ],
    (
      'When unsure, open the official app or type the address yourself.',
      'Jika tidak pasti, buka aplikasi rasmi atau taip alamat itu sendiri.',
    ),
  ),
];

class QuizQuestion {
  const QuizQuestion(this.message, this.isScam, this.why);

  final Words message;
  final bool isScam;
  final Words why;
}

const quiz = [
  QuizQuestion(
    (
      'Your parcel is held at customs. Pay RM3.50 within 24 hours: '
          'pos-malaysia-fee.top',
      'Bungkusan anda ditahan kastam. Bayar RM3.50 dalam masa 24 jam: '
          'pos-malaysia-fee.top',
    ),
    true,
    (
      'A small fee, a deadline and an unofficial website are classic signs.',
      'Bayaran kecil, tarikh akhir dan laman tidak rasmi ialah tanda biasa.',
    ),
  ),
  QuizQuestion(
    (
      'Your TAC is 482913 for a transfer of RM50. Do not share this code with '
          'anyone.',
      'TAC anda ialah 482913 untuk pindahan RM50. Jangan kongsi kod ini dengan '
          'sesiapa.',
    ),
    false,
    (
      "A real code message tells you not to share it. If you didn't request "
          'it, call your bank.',
      'Mesej kod sebenar menyuruh anda tidak berkongsi. Jika anda tidak '
          'memintanya, hubungi bank anda.',
    ),
  ),
  QuizQuestion(
    (
      'Hi Mum, my phone broke. This is my new number. Can you transfer RM800 '
          'now? I will explain later.',
      'Hai mak, telefon saya rosak. Ini nombor baharu saya. Boleh pindahkan '
          'RM800 sekarang? Nanti saya terangkan.',
    ),
    true,
    (
      'Always call the old number first when someone "changes" numbers and '
          'needs money.',
      'Sentiasa hubungi nombor lama dahulu apabila seseorang "menukar" nombor '
          'dan memerlukan wang.',
    ),
  ),
  QuizQuestion(
    (
      'Earn RM300 a day liking videos. No experience. Pay a RM50 deposit to '
          'activate your account.',
      'Jana RM300 sehari dengan menyukai video. Tanpa pengalaman. Bayar '
          'deposit RM50 untuk aktifkan akaun.',
    ),
    true,
    (
      'Real jobs pay you. They never ask for a deposit.',
      'Kerja sebenar membayar anda. Ia tidak meminta deposit.',
    ),
  ),
  QuizQuestion(
    (
      'Reminder: your dental appointment is on Tuesday at 10 am. Reply YES to '
          'confirm.',
      'Peringatan: janji temu gigi anda pada hari Selasa, 10 pagi. Balas YA '
          'untuk sahkan.',
    ),
    false,
    (
      'It asks for no money, code or link. Check that you really have an '
          'appointment.',
      'Ia tidak meminta wang, kod atau pautan. Pastikan anda memang ada janji '
          'temu.',
    ),
  ),
  QuizQuestion(
    (
      "You're invited to our wedding! Install the invitation: Jemputan.apk",
      'Anda dijemput ke majlis perkahwinan kami! Pasang jemputan: Jemputan.apk',
    ),
    true,
    (
      'An invitation is never an app. This file could steal your SMS codes.',
      'Jemputan bukan aplikasi. Fail ini boleh mencuri kod SMS anda.',
    ),
  ),
  QuizQuestion(
    (
      'This is the police. Your IC is linked to money laundering. Move your '
          'savings to a safe account today or be arrested.',
      'Ini pihak polis. Kad pengenalan anda dikaitkan dengan pengubahan wang '
          'haram. Pindahkan simpanan ke akaun selamat hari ini atau ditangkap.',
    ),
    true,
    (
      'The police never ask you to move money to a "safe" account.',
      'Polis tidak pernah meminta anda memindahkan wang ke akaun "selamat".',
    ),
  ),
  QuizQuestion(
    (
      'A friend forwards: "Free RM10 voucher for everyone!" '
          'shopee-voucher-free.click',
      'Kawan memajukan: "Baucar RM10 percuma untuk semua!" '
          'shopee-voucher-free.click',
    ),
    true,
    (
      "It uses Shopee's name but isn't Shopee's website. Friends can forward "
          'scams too.',
      'Ia menggunakan nama Shopee tetapi bukan laman Shopee. Kawan juga boleh '
          'memajukan scam.',
    ),
  ),
];
