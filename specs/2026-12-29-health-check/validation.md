# Validation: Phase 0.3 Health check

The phase can be merged when every item below is true on a fresh clone of the `feature/0.3-health-check` branch, with the shared database details filled in in `backend/.env`. Items marked **(both)** are checked on macOS and on Windows.

## Endpoint

- [ ] **(both)** With `docker compose up backend` running, `curl -i http://localhost:8000/api/v1/health` returns `200` with `{"status":"ok","database":"ok"}`.
- [ ] With the backend stopped, `docker compose run --rm --service-ports -e DB_HOST=127.0.0.1 backend php -S 0.0.0.0:8000 public/index.php` starts Laravel pointed away from the database. (Not `php artisan serve`: it drops `DB_HOST` before starting its server, which then reads `backend/.env`.) `curl -i http://localhost:8000/api/v1/health` then returns `503` with `{"status":"error","database":"error"}`, and the body contains no error message, host name or version.
- [ ] The endpoint answers without a token, and its response sets no session cookie.
- [ ] `backend/openapi.yaml` describes `GET /api/v1/health` with both responses, and `composer.json` has no new package (in particular, no `laravel/sanctum`).

## Flutter app

- [ ] **iOS (macOS):** with the backend running, `fvm flutter run` on the iOS simulator shows "Connected to the server" and "Database: ok".
- [ ] **Android (Windows):** with the backend running, `fvm flutter run` on the Android emulator shows "Connected to the server" and "Database: ok", without setting `API_BASE_URL`.
- [ ] **(both)** With the backend stopped, Retry shows "Can't reach the server" within about 5 seconds. After starting the backend again, Retry shows "Connected to the server".
- [ ] `android:usesCleartextTraffic` is set only in `android/app/src/debug/AndroidManifest.xml`, not in the main manifest.

## Tests

- [ ] **(both)** `docker compose run --rm backend php artisan test` passes, including `HealthTest`.
- [ ] `docker compose run --rm backend ./vendor/bin/pint --test` reports no style issues.
- [ ] **(both)** `cd mobile && fvm flutter test` passes, including the client tests and the four screen states.
- [ ] `cd mobile && fvm flutter analyze` reports no issues.

## Secrets and docs

- [ ] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.
- [ ] `pubspec.lock` is committed together with the `dio` package in `pubspec.yaml`.
- [ ] The README lists the health endpoint and explains `API_BASE_URL`, and `mobile/.env.example` documents it.
