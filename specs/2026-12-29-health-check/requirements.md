# Requirements: Phase 0.3 Health check

## Context

Third phase of **Stage 0: Foundation** in [roadmap.md](../roadmap.md).

> **Outcome:** `GET /api/v1/health` returns OK; Flutter app calls it and shows the result.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Laravel | Serves the first versioned API endpoint, `GET /api/v1/health`, and checks the database connection |
| PostgreSQL (Supabase) | The shared dev database whose connection the endpoint checks |
| Flutter | Calls the endpoint when it starts and shows the result on a temporary screen |

This is the first time the mobile app talks to the Laravel API. It proves the path that every later feature uses works on iOS and Android.

Mission principle: **Privacy of child data.** The endpoint is public, so it says only whether the app and the database are up. It never returns error messages, host names, versions or any data.

Branch: `feature/0.3-health-check`

## Scope

### In scope

- `GET /api/v1/health` in Laravel, without authentication:

  | Situation | Status | Body |
  |---|---|---|
  | Laravel runs and the database answers | `200` | `{"status":"ok","database":"ok"}` |
  | Laravel runs but the database doesn't answer | `503` | `{"status":"error","database":"error"}` |

- Laravel's API routes file (`routes/api.php`) with the `/api/v1` prefix, set up so later phases add their endpoints to it.
- The endpoint described in an OpenAPI file, `backend/openapi.yaml`.
- Pest feature tests for both situations.
- A Flutter API client that reads the API address from `API_BASE_URL`, with a default per platform.
- A temporary Flutter screen, replacing the counter demo, that calls the endpoint at start and shows one of four states:

  | State | When | Shows |
  |---|---|---|
  | Checking | The request is running | A progress indicator and "Checking the server…" |
  | Connected | `200` | "Connected to the server" and "Database: ok" |
  | Database unavailable | `503` | "The server is running, but the database is unavailable" and a Retry button |
  | Server unreachable | No answer within 5 seconds, a network error, or any other status | "Can't reach the server" and a Retry button |

- Flutter unit tests for the client and widget tests for the four states.
- Plain HTTP to the developer's machine works in development: on the Android emulator in debug builds, and on the iOS simulator.
- The README explains the endpoint and how to point the app at another address.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Sanctum, tokens and authenticated endpoints | 1.1 |
| CI running the tests and lint | 0.4 |
| Arabic texts and RTL layout | 0.5 |
| The real start flow (the Stitch Splash screen, log-in) | 1.2 and later |
| Laravel checking the recommender service | Stage 4 |
| HTTPS and a production API address | Stage 7 |

## UI designs

Stitch project: Remix of Arabic Baby Care Onboarding App Edited (`14292862199377992446`)

None. The health screen is temporary and has no design (Decision 5). The project's Splash screen, `شاشة البداية — Splash` (`14405928442321005662`), is built later, with the real start flow.

## Decisions

1. **Owner:** the phase is small, and building both ends lets one person see the whole request path. Decision: **Tasneem implements the whole phase. Montaha checks it on Windows and the Android emulator.**
2. **What the endpoint checks:** since phase 0.2 the Laravel pages need the shared database, but nothing uses the recommender yet. Decision: **check the app and the database with `select 1`, and answer `503` when the query fails.** The response carries no error details, because the endpoint is public. The exception is written to the Laravel log instead. The recommender is checked once Laravel starts calling it.
3. **API routes without `install:api`:** Laravel's `php artisan install:api` also installs Sanctum, which belongs to phase 1.1. Decision: **register `routes/api.php` in `bootstrap/app.php` by hand, with the prefix `api/v1`.** Laravel's built-in `/up` route stays as it is.
4. **API address in Flutter:** the Android emulator reaches the developer's machine as `10.0.2.2`, and the iOS simulator as `localhost`. Decision: **read `API_BASE_URL` with `--dart-define`. Without it, use `http://10.0.2.2:8000` on Android and `http://localhost:8000` on iOS.** This needs no package and no file bundled into the app. A phone on Wi-Fi uses `--dart-define=API_BASE_URL=http://<machine-ip>:8000`. `mobile/.env.example` documents the setting.
5. **Screen:** the Stitch project has no screen for a connection check, and Arabic with RTL comes in phase 0.5. Decision: **a temporary plain screen with English texts, and no Stitch design.** Later phases replace it with the real start flow.
6. **HTTP client:** Flutter needs a way to make requests that tests can replace with a fake. Decision: **the `dio` package.** It has timeouts and interceptors built in, so phase 1.1 can add the Sanctum token to every request in one place. The unit tests give the `Dio` instance a fake `HttpClientAdapter`, written in the test, so they cover every answer without a server and without another package. Added with `fvm flutter pub add dio`.
7. **Plain HTTP in development:** Android blocks plain HTTP by default, and iOS limits it. Decision: **allow it on Android in the debug manifest only (`android:usesCleartextTraffic="true"` in `android/app/src/debug/AndroidManifest.xml`), and on iOS for local addresses only (`NSAllowsLocalNetworking` in `Info.plist`).** Release builds keep Android's default, and iOS still blocks plain HTTP to internet hosts.
8. **Timeout:** without one, a request to an address that never answers keeps the screen on "Checking" for a long time. Decision: **5 seconds, then the unreachable state.** (Replaced on 2026-12-30: 15 seconds, see Decision 11 of [phase 0.5](../2026-12-30-arabic-rtl-setup/requirements.md).)
9. **OpenAPI:** tech-stack.md asks for a documented API contract. This is the first endpoint, so the contract starts here. Decision: **a hand-written `backend/openapi.yaml` (OpenAPI 3.1), with no package.** Later phases add their endpoints to it.
