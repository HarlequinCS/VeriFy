@extends('pages.layout')
@section('title', $ms ? 'Terma Penggunaan' : 'Terms of Use')
@section('content')
@if ($ms)
<h1>Terma Penggunaan</h1>
<p>Dikemas kini 28 Disember 2026.</p>
<h2>Panduan, bukan jaminan</h2>
<p>VeriFy menggunakan AI dan peraturan automatik yang boleh membuat kesilapan. "Tiada ancaman ditemui" tidak bermaksud sesuatu itu selamat. Sentiasa sahkan melalui laman web atau nombor rasmi sebelum membayar atau berkongsi maklumat.</p>
<h2>Bukan perkhidmatan kecemasan</h2>
<p>Laporan dalam VeriFy bukan laporan polis. Jika anda ditipu, hubungi bank anda dan 997 dengan segera, kemudian buat laporan polis.</p>
<h2>Penggunaan yang adil</h2>
<ul>
<li>Laporkan hanya perkara yang anda benar-benar percaya ialah scam.</li>
<li>Jangan hantar maklumat peribadi orang lain tanpa sebab.</li>
<li>Jangan cuba mengelak had harian, mengganggu perkhidmatan atau menyalahgunakannya.</li>
</ul>
<p>Kami boleh membuang laporan palsu atau menyekat akaun yang menyalahgunakan VeriFy.</p>
<h2>Perkhidmatan</h2>
<p>VeriFy ialah projek pelajar percuma. Ia mungkin berubah, terhenti atau tidak tersedia pada bila-bila masa.</p>
@else
<h1>Terms of Use</h1>
<p>Updated 28 December 2026.</p>
<h2>Guidance, not a guarantee</h2>
<p>VeriFy uses AI and automatic rules that can make mistakes. "No threats found" doesn't mean something is safe. Always confirm through an official website or number before you pay or share information.</p>
<h2>Not an emergency service</h2>
<p>A report in VeriFy is not a police report. If you've been scammed, call your bank and 997 right away, then make a police report.</p>
<h2>Fair use</h2>
<ul>
<li>Only report things you honestly believe are scams.</li>
<li>Don't submit other people's personal information without a reason.</li>
<li>Don't try to get around the daily limits, disrupt the service or misuse it.</li>
</ul>
<p>We may remove false reports or block accounts that misuse VeriFy.</p>
<h2>The service</h2>
<p>VeriFy is a free student project. It may change, stop or be unavailable at any time.</p>
@endif
@endsection
