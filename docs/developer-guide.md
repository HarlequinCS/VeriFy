# Developer guide

## Set up

You need Flutter 3.47, the Android SDK, PHP 8.4, Composer and MySQL 8.

1. Download `google-services.json` from the Firebase project into `app/android/app/`.
2. Create a MySQL database named `verify`.
3. In `backend/`:
   ```
   composer install
   copy .env.example .env
   php artisan key:generate
   php artisan migrate --seed
   ```
4. Add `DEEPSEEK_API_KEY` and `SAFE_BROWSING_API_KEY` to `backend/.env`. Never commit this file.

## Run

- API, from `backend/`: `php artisan serve`
- App on the Android emulator, from `app/`: `flutter run`
- App on a phone: `flutter run --dart-define=API_BASE_URL=https://YOUR-ADDRESS/api`

### Without the real Firebase project

1. `npx firebase-tools emulators:start --only auth,firestore --project verify-a0360`
2. Start the API with `FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099` and `FIRESTORE_EMULATOR_HOST=127.0.0.1:8080`.
3. Run the app with `--dart-define=USE_FIREBASE_EMULATORS=true`.

## Settings in `backend/.env`

| Setting | Default | Purpose |
|---|---|---|
| `DAILY_MESSAGE_LIMIT`, `DAILY_LINK_LIMIT`, `DAILY_IMAGE_LIMIT` | 10, 10, 5 | Checks per person per day |
| `DAILY_AI_LIMIT` | 500 | Paid AI requests per day for everyone |
| `REQUIRE_VERIFIED_EMAIL` | true | Blocks checks until the email is verified |
| `FIREBASE_WEB_API_KEY` | empty | Turns on the web deletion form |
| `CONTACT_EMAIL` | verify@scanwithveritas.tech | Shown on the web pages |

## Test

| Command | Checks |
|---|---|
| `php artisan test` | API, access control, limits, translations and web pages |
| `vendor/bin/pint --test` | PHP style |
| `composer audit` | Known problems in PHP libraries |
| `flutter test` | Screens, languages, small screens and account flows |
| `flutter analyze` | Dart code |
| `php artisan verify:evaluate` | Detection accuracy. Uses DeepSeek credit; `--rules-only` doesn't. |

Before a release, also check by hand: register and verify an email, check each input type, share from another app, take a photo, delete a test account.

## Languages

- App: write both languages together, `context.tr('English', 'Malay')`.
- API: wrap English text in `__()` and add the Malay text to `backend/lang/ms.json`.
