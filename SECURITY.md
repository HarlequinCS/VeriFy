# Security

## Report a problem

Email **verify@scanwithveritas.tech** with the steps to reproduce it. Please don't open a public issue or test with other people's accounts.

## How VeriFy is protected

| Area | Protection |
|---|---|
| Login | Firebase Authentication. The API checks each login token's signature, project and expiry. |
| History | Firestore rules let each account read, add and delete only its own checks. Results can't be edited. |
| Private details | Phone, IC, card, account and code patterns are masked before text is stored or sent to AI. |
| Images | Read on the phone, never uploaded. Temporary copies are deleted. |
| Links | Shown as plain text and never opened by the app or server. Shared warnings contain broken links. |
| Costs | Daily limits per mailbox, a total daily AI limit and a per-minute request limit. |
| Account deletion | Needs the password again and removes data from Firestore and MySQL. |
| Secrets | API keys exist only in the server's `.env`. The signing key is never committed. |
| Web pages | Strict Content Security Policy, no framing, no cookies and no third-party scripts. |
| Android | Encrypted connections only, no cloud backup of app data, and no permission to read SMS, contacts or files. |
| Code | Tests and dependency checks run on GitHub for every push. |

## Known limits

- AI and rules can be wrong, and someone may write a message designed to avoid detection.
- Masking recognises patterns. It can miss names, addresses and unusual formats.
- Someone with many mailboxes can still create several accounts. False community reports are possible until the admin panel exists.
- A login token stays valid for up to one hour after a password change.
- VeriFy depends on Google Firebase, DeepSeek and Cloudflare, and runs on one server.
- The Firebase key inside the APK is a public identifier, not a secret. Firestore rules and login checks protect the data.
- No review can prove that an app has no weaknesses.

## If a key leaks

1. Create a new key with the provider and delete the old one.
2. Update `.env` on the server, then run `php artisan optimize`.
3. Check the provider's usage page for unknown use.
