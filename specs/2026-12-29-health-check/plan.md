# Plan: Phase 0.3 Health check

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

Groups 1 and 2 don't depend on each other. Group 2 can be built and tested against a fake client before the endpoint exists, but trying it on a simulator needs group 1. Group 3 comes last.

## 1. Health endpoint (Laravel)

Owner: Tasneem

1.1 [x] Add `backend/routes/api.php`, and register it in `backend/bootstrap/app.php` with `apiPrefix: 'api/v1'`. Don't run `php artisan install:api` (it installs Sanctum).
1.2 [x] Add `GET /health` to `routes/api.php`, handled by `App\Http\Controllers\HealthController`. It runs `select 1` on the default connection and answers `200 {"status":"ok","database":"ok"}`. If the query throws, it logs the exception and answers `503 {"status":"error","database":"error"}`.
1.3 [x] Add `backend/tests/Feature/HealthTest.php`. It checks that:
  - `GET /api/v1/health` returns 200 with exactly `{"status":"ok","database":"ok"}`
  - when the database can't be reached, it returns 503 with exactly `{"status":"error","database":"error"}`, and the body contains no error message
  - the endpoint needs no authentication and sets no session cookie
1.4 [x] Add `backend/openapi.yaml` (OpenAPI 3.1) describing `GET /api/v1/health` and both responses.
1.5 [x] Run the tests: `docker compose run --rm backend php artisan test`. They must pass.
1.6 [x] Check the code style: `docker compose run --rm backend ./vendor/bin/pint --test`.
1.7 [x] Run `docker compose up backend`, and check that `curl -i http://localhost:8000/api/v1/health` returns 200 with the shared database.
1.8 [x] Fix the 503 check in validation.md: `php artisan serve` passes only a few environment variables to its server, so `-e DB_HOST=127.0.0.1` never reached Laravel and the endpoint still answered 200. The check now starts PHP's built-in server directly (`php -S 0.0.0.0:8000 public/index.php`), which keeps the variable.

## 2. Health screen (Flutter)

Owner: Tasneem

2.1 [x] Add the `dio` package: `cd mobile && fvm flutter pub add dio`. Commit `pubspec.yaml` and `pubspec.lock` together.
2.2 [x] Add `mobile/lib/config/api_config.dart`: reads `API_BASE_URL` from `--dart-define`, and otherwise uses `http://10.0.2.2:8000` on Android and `http://localhost:8000` on iOS.
2.3 [x] Add `mobile/lib/api/health_api.dart`: calls `GET <base>/api/v1/health` with a 5-second timeout (`connectTimeout` and `receiveTimeout`), using an injected `Dio`. It returns one of three results: connected, database unavailable (503) or unreachable (timeout, network error or any other answer). Dio throws a `DioException` for non-2xx answers, so a 503 is read from the exception's response.
2.4 [x] Add `mobile/test/api/health_api_test.dart`, with a fake `HttpClientAdapter` set on the `Dio` instance: 200, 503, another status (500), an invalid body, a network error and a timeout each give the right result.
2.5 [x] Add `mobile/lib/screens/health_screen.dart` with the four states and texts in requirements.md. Retry runs the check again.
2.6 [x] Replace the counter demo in `mobile/lib/main.dart` with the health screen.
2.7 [x] Replace `mobile/test/widget_test.dart` with widget tests for the four states and for Retry, using a fake client.
2.8 [x] Allow plain HTTP in development: `android:usesCleartextTraffic="true"` in `mobile/android/app/src/debug/AndroidManifest.xml`, and `NSAppTransportSecurity` → `NSAllowsLocalNetworking` = `true` in `mobile/ios/Runner/Info.plist`.
2.9 [x] Document `API_BASE_URL` in `mobile/.env.example`.
2.10 [x] Run the tests and the analyzer: `cd mobile && fvm flutter test` and `fvm flutter analyze`. Both must pass without issues.
2.11 [x] With `docker compose up backend` running, run `fvm flutter run` on the iOS simulator and check that the screen shows "Connected to the server". Stop the backend, tap Retry, and check that it shows "Can't reach the server". Done on 2026-12-29 with a hot restart instead of a tap (the simulator ran without a window); tapping Retry by hand is still checked in validation.md, and the widget tests cover it.

## 3. Docs and wrap-up

Owner: Tasneem (3.1–3.3), Montaha (3.4)

3.1 [x] Update the root `README.md`: add the health endpoint to *Daily commands*, and explain `--dart-define=API_BASE_URL=...` for a phone on Wi-Fi.
3.2 [x] Check that no `.env` file or credentials are tracked by git.
3.3 [x] Go through [validation.md](validation.md) and tick the macOS and iOS items.
3.4 [x] On Windows, check the Windows and Android items in [validation.md](validation.md).
