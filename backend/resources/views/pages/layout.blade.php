<!DOCTYPE html>
<html lang="{{ $ms ? 'ms' : 'en' }}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>@yield('title') · VeriFy</title>
<link rel="icon" href="/images/verify.png">
<style nonce="{{ $nonce }}">
:root{color-scheme:light dark;--bg:#eff9ff;--card:#fff;--ink:#061431;--muted:#364962;--accent:#042454;--on:#fff;--line:#c9e3ee;--bad:#aa1524}
@media(prefers-color-scheme:dark){:root{--bg:#07142b;--card:#10233f;--ink:#eaf6ff;--muted:#b3c7da;--accent:#5fe0da;--on:#04203a;--line:#25405f;--bad:#ff9a9a}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.6 system-ui,Roboto,sans-serif}
header,main,footer{max-width:720px;margin:auto;padding:16px 20px}
header{display:flex;justify-content:space-between;align-items:center}
header a{font-weight:800;font-size:22px;color:var(--ink);text-decoration:none}
nav a{font-size:15px;font-weight:600}
main{background:var(--card);border:1px solid var(--line);border-radius:22px;padding:24px}
@media(max-width:760px){main{margin:0 12px}}
h1{font-size:32px;line-height:1.15;margin:0 0 12px;letter-spacing:-.03em}h2{font-size:20px;margin:28px 0 6px}
a{color:var(--accent)}li{margin:6px 0}
footer{font-size:14px;color:var(--muted)}footer a{margin-right:14px;display:inline-block;padding:6px 0}
.button,button{display:inline-block;min-height:48px;padding:12px 22px;border:0;border-radius:16px;background:var(--accent);color:var(--on);font:700 17px system-ui;text-decoration:none;cursor:pointer}
button:disabled{opacity:.6}
label{display:block;margin:14px 0;font-weight:600}
input:not([type=checkbox]){display:block;width:100%;min-height:48px;margin-top:4px;padding:10px 14px;border:1px solid var(--muted);border-radius:12px;background:var(--bg);color:var(--ink);font:inherit}
#status{font-weight:600}.bad{color:var(--bad)}
</style>
</head>
<body>
<header>
<a href="/{{ $ms ? '?lang=ms' : '' }}">VeriFy</a>
<nav><a href="?lang={{ $ms ? 'en' : 'ms' }}">{{ $ms ? 'English' : 'Bahasa Melayu' }}</a></nav>
</header>
<main>@yield('content')</main>
<footer>
<a href="/privacy{{ $ms ? '?lang=ms' : '' }}">{{ $ms ? 'Privasi' : 'Privacy' }}</a>
<a href="/terms{{ $ms ? '?lang=ms' : '' }}">{{ $ms ? 'Terma' : 'Terms' }}</a>
<a href="/delete-account{{ $ms ? '?lang=ms' : '' }}">{{ $ms ? 'Padam akaun' : 'Delete account' }}</a>
<a href="mailto:{{ config('verify.contact_email') }}">{{ config('verify.contact_email') }}</a>
</footer>
</body>
</html>
