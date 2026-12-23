# VeriFy

An AI-powered Flutter app that checks messages, links and screenshots for scams. ITT632 group project.

## Structure
- `app/`: Flutter Android app
- `backend/`: Laravel API and MySQL database (the in-house web service)
- `firestore.rules`: security rules for scan history
- `docs/`: report draft, video outline, screenshots and test results

## Setup
You need Flutter, the Android SDK, PHP 8.3 or later, Composer and MySQL.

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
5. Publish `firestore.rules` in Firebase console, under Firestore Database, then Rules.

## Run
- API, from `backend/`: `php artisan serve`
- App, from `app/`: `flutter run`
- Physical phone: `flutter run --dart-define=API_BASE_URL=https://YOUR-ADDRESS/api`

## Daily limits
Each account gets 10 message, 10 link and 5 image checks a day. To change this, set `DAILY_MESSAGE_LIMIT`, `DAILY_LINK_LIMIT` or `DAILY_IMAGE_LIMIT` in `backend/.env`.

## Test
- `php artisan test` and `flutter test`
- `php artisan verify:evaluate` measures accuracy on 40 sample messages using DeepSeek credit (add `--rules-only` to avoid that)

To test logins without touching the real project, run `npx firebase-tools emulators:start --only auth,firestore --project verify-a0360`. Start the API with `FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099` and `FIRESTORE_EMULATOR_HOST=127.0.0.1:8080`, and run the app with `--dart-define=USE_FIREBASE_EMULATORS=true`.
