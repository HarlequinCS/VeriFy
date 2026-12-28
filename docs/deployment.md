# Deployment

Phone → Cloudflare → Nginx → PHP container (`verify-php`) → MySQL container (`verify-db`)

## Update the server

1. Back up the database.
2. Get the new code: `git pull --ff-only`
3. In the PHP container: `composer install --no-dev --optimize-autoloader`
4. `php artisan migrate --force`, `php artisan db:seed --force`, then `php artisan optimize`
5. Reload PHP: `docker exec verify-php sh -c 'kill -USR2 1'`. Don't use `docker kill`, which stops the container from starting after a reboot.
6. Check that `/api/health` returns 200 and `/api/scan/limits` returns 401.

The server's `.env` must have `APP_ENV=production` and `APP_DEBUG=false`. Publish `firestore.rules` in the Firebase console whenever it changes.

## Email

Firebase sends verification and password emails through our mail server: Firebase console → Authentication → Templates → SMTP settings. The password is stored only there and on the mail server.

## Backups and monitoring

- A daily job on the server saves the MySQL database and keeps 14 days.
- GitHub checks `/api/health` every hour and emails the repository owner if it fails.
- App crashes appear in Firebase Crashlytics.

## Release the app

Release builds need `app/android/key.properties` and `app/android/verify-release.jks`. **Keep a private backup of both.** Without them, nobody can update an installed copy of the app.

1. Raise `version` in `app/pubspec.yaml` and update `CHANGELOG.md`.
2. Run the tests in the [developer guide](developer-guide.md).
3. `flutter build apk --release --dart-define=API_BASE_URL=https://verify.chendawan.com/api`
4. Create a GitHub release with the APK and its SHA-256.
