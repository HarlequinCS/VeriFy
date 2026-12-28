@extends('pages.layout')
@section('title', $ms ? 'Semak mesej dan pautan scam' : 'Check messages and links for scams')
@section('content')
@if ($ms)
<h1>Semak sebelum anda percaya</h1>
<p>VeriFy ialah aplikasi Android yang menyemak mesej, pautan dan tangkapan skrin untuk tanda-tanda scam.</p>
<p><a class="button" href="{{ config('verify.download_url') }}">Muat turun untuk Android</a></p>
<p>Sudah ditipu? Hubungi bank anda dan Pusat Respons Scam Kebangsaan di <a href="tel:997">997</a> dengan segera.</p>
@else
<h1>Check before you trust it</h1>
<p>VeriFy is an Android app that checks messages, links and screenshots for signs of a scam.</p>
<p><a class="button" href="{{ config('verify.download_url') }}">Download for Android</a></p>
<p>Already been scammed? Call your bank and the National Scam Response Centre at <a href="tel:997">997</a> right away.</p>
@endif
@endsection
