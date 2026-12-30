# Validation: Phase 0.3 Health check

The phase can be merged when every item below is true on a fresh clone of the `feature/0.3-health-check` branch, with the shared database details filled in in `backend/.env`. Items marked **(both)** are checked on macOS and on Windows.

## Endpoint

- [x] **(both)** With `docker compose up backend` running, `curl -i http://localhost:8000/api/v1/health` returns `200` with `{"status":"ok","database":"ok"}`. *macOS: passed 2026-12-29. Windows: passed 2026-12-30.*
- [x] With the backend stopped, `docker compose run --rm --service-ports -e DB_HOST=127.0.0.1 backend php -S 0.0.0.0:8000 public/index.php` starts Laravel pointed away from the database. (Not `php artisan serve`: it drops `DB_HOST` before starting its server, which then reads `backend/.env`.) `curl -i http://localhost:8000/api/v1/health` then returns `503` with `{"status":"error","database":"error"}`, and the body contains no error message, host name or version.
- [x] The endpoint answers without a token, and its response sets no session cookie.
- [x] `backend/openapi.yaml` describes `GET /api/v1/health` with both responses, and `composer.json` has no new package (in particular, no `laravel/sanctum`).

## Flutter app

- [x] **iOS (macOS):** with the backend running, `fvm flutter run` on the iOS simulator shows "Connected to the server" and "Database: ok".
- [x] **Android (Windows):** with the backend running, `fvm flutter run` on the Android emulator shows "Connected to the server" and "Database: ok", without setting `API_BASE_URL`.
- [x] **(both)** With the backend stopped, Retry shows "Can't reach the server" within about 5 seconds. After starting the backend again, Retry shows "Connected to the server". *macOS: passed 2026-12-30 (iOS simulator, Retry tapped by hand: "Connected to the server" with the backend running, "Can't reach the server" after stopping it). Windows: passed 2026-12-30 (Android emulator).*
- [x] `android:usesCleartextTraffic` is set only in `android/app/src/debug/AndroidManifest.xml`, not in the main manifest.

## Tests

- [x] **(both)** `docker compose run --rm backend php artisan test` passes, including `HealthTest`. *macOS: passed 2026-12-29. Windows: passed 2026-12-30.*
- [x] `docker compose run --rm backend ./vendor/bin/pint --test` reports no style issues.
- [x] **(both)** `cd mobile && fvm flutter test` passes, including the client tests and the four screen states. *macOS: passed 2026-12-29. Windows: passed 2026-12-30.*
- [x] `cd mobile && fvm flutter analyze` reports no issues.

## Secrets and docs

- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.
- [x] `pubspec.lock` is committed together with the `dio` package in `pubspec.yaml`.
- [x] The README lists the health endpoint and explains `API_BASE_URL`, and `mobile/.env.example` documents it.
