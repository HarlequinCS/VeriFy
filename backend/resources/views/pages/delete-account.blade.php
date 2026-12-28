@extends('pages.layout')
@section('title', $ms ? 'Padam akaun' : 'Delete account')
@section('content')
@php
    $key = config('verify.firebase.web_api_key');
    $email = config('verify.contact_email');
    $emulator = app()->environment('local') ? config('verify.firebase.auth_emulator') : null;
    $text = $ms
    ? ['busy' => 'Sedang memadam…', 'done' => 'Akaun anda telah dipadam.', 'login' => 'E-mel atau kata laluan tidak betul.', 'fail' => 'Akaun tidak dapat dipadam. Sila cuba lagi.']
    : ['busy' => 'Deleting…', 'done' => 'Your account has been deleted.', 'login' => 'The email or password is incorrect.', 'fail' => "Couldn't delete the account. Please try again."];
@endphp
<h1>{{ $ms ? 'Padam akaun VeriFy anda' : 'Delete your VeriFy account' }}</h1>
<p>{{ $ms ? 'Ini memadam log masuk, profil, sejarah semakan, laporan dan hasil semakan anda secara kekal. Salinan sandaran pelayan dipadam dalam masa 14 hari.' : 'This permanently deletes your login, profile, check history, reports and check outcomes. Server backups are cleared within 14 days.' }}</p>
<p>{{ $ms ? 'Dalam aplikasi: Profil, kemudian Padam akaun.' : 'In the app: Profile, then Delete account.' }}</p>
@if ($key)
<form id="form">
<label>{{ $ms ? 'E-mel' : 'Email' }}<input type="email" id="email" autocomplete="username" required></label>
<label>{{ $ms ? 'Kata laluan' : 'Password' }}<input type="password" id="password" autocomplete="current-password" required></label>
<label><input type="checkbox" required> {{ $ms ? 'Saya faham perkara ini tidak boleh dibatalkan.' : "I understand this can't be undone." }}</label>
<button>{{ $ms ? 'Padam akaun saya' : 'Delete my account' }}</button>
<p id="status" role="status"></p>
</form>
<script nonce="{{ $nonce }}">
const auth = {{ Js::from(($emulator ? "http://{$emulator}/" : 'https://').'identitytoolkit.googleapis.com/v1/accounts:') }};
const key = {{ Js::from($key) }};
const text = {{ Js::from($text) }};
const form = document.getElementById('form'), status = document.getElementById('status');
const call = (url, body) => fetch(url, {method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify(body)});
form.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = form.querySelector('button');
    button.disabled = true;
    status.className = '';
    status.textContent = text.busy;
    try {
        const login = await call(auth + 'signInWithPassword?key=' + key, {
            email: form.email.value.trim(), password: form.password.value, returnSecureToken: true,
        });
        if (login.status === 400) throw text.login;
        if (!login.ok) throw text.fail;
        const {idToken} = await login.json();
        const data = await fetch('/api/account', {method: 'DELETE', headers: {
            Accept: 'application/json', 'Accept-Language': document.documentElement.lang, Authorization: 'Bearer ' + idToken,
        }});
        if (!data.ok) throw text.fail;
        if (!(await call(auth + 'delete?key=' + key, {idToken})).ok) throw text.fail;
        form.innerHTML = '';
        form.append(status);
        status.textContent = text.done;
    } catch (error) {
        status.className = 'bad';
        status.textContent = typeof error === 'string' ? error : text.fail;
        button.disabled = false;
    }
});
</script>
@endif
<p>{{ $ms ? 'Tidak dapat log masuk? E-mel' : "Can't log in? Email" }} <a href="mailto:{{ $email }}">{{ $email }}</a> {{ $ms ? 'daripada alamat e-mel akaun anda.' : "from your account's email address." }}</p>
@endsection
