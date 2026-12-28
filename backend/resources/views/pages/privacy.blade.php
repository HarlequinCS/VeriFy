@extends('pages.layout')
@section('title', $ms ? 'Dasar Privasi' : 'Privacy Policy')
@section('content')
@php
    $email = config('verify.contact_email');
@endphp
@if ($ms)
<h1>Dasar Privasi</h1>
<p>Dikemas kini 28 Disember 2026. VeriFy ialah projek pelajar yang menyemak mesej dan pautan untuk tanda-tanda scam.</p>
<h2>Apa yang kami simpan</h2>
<ul>
<li><b>Akaun:</b> e-mel anda dan, jika anda menambahnya, nama paparan, gambar profil dan markah kuiz. Kata laluan diurus oleh Firebase Authentication dan kami tidak boleh melihatnya.</li>
<li><b>Sejarah semakan:</b> teks yang disemak (sehingga 1,000 aksara) dan keputusannya. Nombor telefon, kad pengenalan dan akaun yang kami kesan akan disembunyikan dahulu, tetapi penyembunyian ini tidak sempurna.</li>
<li><b>Hasil semakan:</b> jenis, markah dan maklum balas anda, tanpa teks yang disemak.</li>
<li><b>Laporan scam:</b> teks yang anda laporkan, selepas butiran peribadi disembunyikan. Pengguna lain hanya melihat jumlah laporan dan laman web yang dilaporkan oleh beberapa orang.</li>
<li><b>Data teknikal:</b> log pelayan dan, jika aplikasi terhenti, laporan ralat dengan model telefon anda.</li>
</ul>
<p>Imej dibaca pada telefon anda dan tidak dimuat naik.</p>
<h2>Siapa yang memproses data</h2>
<ul>
<li><b>Google Firebase:</b> log masuk, sejarah dan laporan ralat.</li>
<li><b>DeepSeek:</b> menganalisis teks selepas butiran peribadi disembunyikan.</li>
<li><b>Google Safe Browsing:</b> menyemak pautan yang anda hantar.</li>
<li><b>Cloudflare dan pelayan kami sendiri:</b> menghantar dan menyimpan data aplikasi serta menghantar e-mel akaun.</li>
</ul>
<p>Sesetengah perkhidmatan ini memproses data di luar Malaysia, dan DeepSeek berpangkalan di China. Kami tidak menjual data anda atau memaparkan iklan.</p>
<h2>Pilihan anda</h2>
<ul>
<li>Lihat dan padam sejarah anda dalam aplikasi pada bila-bila masa.</li>
<li>Muat turun data anda atau ubah butiran anda di Profil.</li>
<li>Padam akaun anda di Profil atau di <a href="/delete-account?lang=ms">halaman padam akaun</a>. Ini memadam akaun, sejarah, laporan dan hasil semakan anda.</li>
</ul>
<h2>Tempoh simpanan</h2>
<p>Data disimpan sehingga anda memadamnya. Salinan sandaran pelayan mungkin mengandungi data yang dipadam sehingga 14 hari lagi.</p>
<h2>Hubungi kami</h2>
<p>Untuk soalan atau permintaan tentang data anda, e-mel <a href="mailto:{{ $email }}">{{ $email }}</a>.</p>
@else
<h1>Privacy Policy</h1>
<p>Updated 28 December 2026. VeriFy is a student project that checks messages and links for signs of a scam.</p>
<h2>What we keep</h2>
<ul>
<li><b>Account:</b> your email and, if you add them, a display name, profile picture and quiz score. Firebase Authentication handles your password and we can't see it.</li>
<li><b>Check history:</b> the text you checked (up to 1,000 characters) and its result. Phone, IC and account numbers we detect are hidden first, but this isn't perfect.</li>
<li><b>Check outcomes:</b> the type, score and your feedback, without the text you checked.</li>
<li><b>Scam reports:</b> the text you report, after personal details are hidden. Other users only see totals and websites reported by several people.</li>
<li><b>Technical data:</b> server logs and, if the app crashes, an error report with your phone model.</li>
</ul>
<p>Images are read on your phone and are never uploaded.</p>
<h2>Who processes it</h2>
<ul>
<li><b>Google Firebase:</b> login, history and crash reports.</li>
<li><b>DeepSeek:</b> analyses the text after personal details are hidden.</li>
<li><b>Google Safe Browsing:</b> checks the links you submit.</li>
<li><b>Cloudflare and our own servers:</b> deliver and store the app's data, and send account emails.</li>
</ul>
<p>Some of these services process data outside Malaysia, and DeepSeek is based in China. We don't sell your data or show ads.</p>
<h2>Your choices</h2>
<ul>
<li>See and delete your history in the app at any time.</li>
<li>Download your data or change your details in Profile.</li>
<li>Delete your account in Profile or on the <a href="/delete-account">account deletion page</a>. This removes your account, history, reports and check outcomes.</li>
</ul>
<h2>How long we keep it</h2>
<p>We keep your data until you delete it. Server backups may hold deleted data for up to 14 more days.</p>
<h2>Contact</h2>
<p>For questions or requests about your data, email <a href="mailto:{{ $email }}">{{ $email }}</a>.</p>
@endif
@endsection
