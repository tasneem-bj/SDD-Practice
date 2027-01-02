# Smart Child Health Tracker

A smart application for parents to track their children's vaccinations, nutrition, and growth from birth to 36 months.

> This app is a supporting information tool and does not replace consulting a doctor.

## Features

- **Vaccinations:** automatic schedule from the birth date, with rescheduling when a vaccine is delayed.
- **Nutrition:** safe meal suggestions based on the child's age and food allergies, ranked by the child's preferences learned from the parent's food ratings.
- **Growth:** height and weight tracking against WHO growth standards.
- **Developmental stages:** guidance cards for each age stage.
- **Reminders:** notifications for vaccinations, monthly measurements, new stages, and growth outside the normal range.
- **Admin dashboard:** manage users, vaccination rules, foods, allergies, and stage content.

## Tech Stack

- **Mobile app:** Flutter
- **Backend & admin dashboard:** Laravel (admin dashboard in Blade + Tailwind CSS)
- **Database:** PostgreSQL (Supabase)
- **Authentication:** Laravel Sanctum
- **Notifications:** Firebase Cloud Messaging
- **Meal recommendations:** Python microservice (FastAPI)

## Development Setup

Everyone works with the same tool versions, on macOS and Windows:

| Part | How it runs | Version pinned in |
|---|---|---|
| `backend/` (Laravel) | Docker (PHP 8.4, Composer 2, Node 24) | `docker/backend/Dockerfile` |
| `recommender/` (FastAPI) | Docker (Python 3.11) | `compose.yaml` |
| `mobile/` (Flutter) | Natively, through FVM | `.fvmrc` |

Library versions are locked by `composer.lock`, `package-lock.json`, `pubspec.lock` and `recommender/requirements.txt`. **Don't install PHP, Composer or Python yourself**, and always use `fvm flutter`, not plain `flutter`.

### 1. Install the tools (once per machine)

| Tool | macOS | Windows |
|---|---|---|
| Git | Included with Xcode Command Line Tools | [git-scm.com](https://git-scm.com) |
| Docker Desktop | [docker.com](https://www.docker.com/products/docker-desktop/) | Same, with the **WSL 2** backend turned on |
| FVM | `curl -fsSL https://fvm.app/install.sh \| bash` | `choco install fvm` |
| Platform SDK | Xcode (iOS simulator) | Android Studio (Android emulator) |
| Editor | VS Code: accept the recommended extensions when asked | Same |

**Windows only:**

- Turn on **Developer Mode** (Settings → System → For developers). FVM needs it to create its SDK link.
- Before cloning, run `git config --global core.autocrlf false`. The repo's `.gitattributes` handles line endings.

### 2. First-time setup in the repo

```sh
git clone https://github.com/tasneem-bj/SDD-Practice.git
cd SDD-Practice
docker compose build          # builds the backend image
fvm install                   # downloads the Flutter version in .fvmrc
cp backend/.env.example backend/.env          # then fill in the values (see below)
cp recommender/.env.example recommender/.env
cp mobile/.env.example mobile/.env
docker compose run --rm backend composer install
docker compose run --rm backend npm install
docker compose run --rm backend php artisan key:generate
cd mobile && fvm flutter pub get
```

There is no local database. Both developers use one **shared Supabase dev project**, and the automated tests use in-memory SQLite. The Laravel pages need the database connection, because sessions are stored there. Fill in these values in `backend/.env`:

| Setting | Value |
|---|---|
| `DB_HOST` | Session pooler host, like `aws-0-<region>.pooler.supabase.com` |
| `DB_USERNAME` | `postgres.<project-ref>`, with nothing after the project ref |
| `DB_PASSWORD` | The database password. Put it in single quotes if it contains `#`, `$` or spaces |

`DB_CONNECTION`, `DB_PORT`, `DB_DATABASE` and `DB_SSLMODE` are already set in `backend/.env.example`; keep them as they are. Get the values from your teammate privately (never through git, a PR, an issue or an AI chat). The host and username are also in the Supabase dashboard: open the project, click **Connect** and choose **Session pooler**. To check the connection, run `docker compose run --rm backend php artisan migrate:status`.

#### Connecting Google Stitch

The screens in our Google Stitch project are the visual reference for the app and the admin dashboard (see *UI designs* in [tech-stack.md](specs/tech-stack.md#ui-designs)). Claude Code reads them through a Stitch connection, which each developer sets up once:

1. Get **your own** API key from the Stitch settings.
2. Add the Stitch connection to Claude Code on your own machine only: in your user-level Claude Code settings, or with the key in an environment variable.
3. **Never commit the key**: not in a spec, the README, the CHANGELOG, `.mcp.json` or any other project file.

### 3. Daily commands

| Task | Command |
|---|---|
| Start backend + recommender | `docker compose up` |
| Laravel app | http://localhost:8000 |
| API health check | `curl -i http://localhost:8000/api/v1/health`: `200 {"status":"ok","database":"ok"}`, or `503` when the database doesn't answer |
| Recommender API docs | http://localhost:8001/docs |
| Emails sent by Laravel (Mailpit) | http://localhost:8025. It starts with the backend, and nothing leaves your computer |
| Run an artisan / composer / npm command | `docker compose run --rm backend php artisan <command>` |
| Migrate the shared dev database | `... php artisan migrate:status` first, then `... php artisan migrate` (see the rules below) |
| Laravel tests | `docker compose run --rm backend php artisan test` |
| Laravel code style | `docker compose run --rm backend ./vendor/bin/pint` (add `--test` to only check) |
| Python tests | `docker compose run --rm recommender pytest` |
| Python lint and format | `docker compose run --rm recommender ruff check .` and `docker compose run --rm recommender ruff format .` |
| Flutter app | `cd mobile && fvm flutter run` |
| Flutter tests | `cd mobile && fvm flutter test` |
| Flutter lint and format | `cd mobile && fvm flutter analyze` and `fvm dart format lib test` |
| Stop everything | `docker compose down` |

#### Pointing the app at the API

The Flutter app finds the Laravel API without any setting on the emulator and simulator: `http://10.0.2.2:8000` on Android and `http://localhost:8000` on iOS. Start the backend first (`docker compose up backend`). To check that the API answers, run `curl -i http://localhost:8000/api/v1/health`. When the app can't reach it, log-in and sign-up say so in a red box.

On a real phone on the same Wi-Fi, pass your machine's IP address:

```sh
cd mobile && fvm flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

This has been checked on the emulator and simulator, not yet on a real phone.

Plain HTTP is allowed only for development: in Android debug builds, and for local addresses on iOS. The API is described in [backend/openapi.yaml](backend/openapi.yaml).

### API log-in

Parents log in with a Sanctum token, one per device:

| Endpoint | Sends | Returns |
|---|---|---|
| `POST /api/v1/register` | `name`, `email`, `password` | `201` with the account, and no token. Emails a 6-digit code |
| `POST /api/v1/email/verify` | `email`, `code` | `204`: the account is verified and can log in |
| `POST /api/v1/email/resend` | `email` | `204`: emails a new code, once a minute at most |
| `POST /api/v1/password/forgot` | `email` | `204`: emails a code for a new password, once a minute at most |
| `POST /api/v1/password/check-code` | `email`, `code` | `204`: the code is right, and still works |
| `POST /api/v1/password/reset` | `email`, `code`, `password` | `204`: the password is changed and the code is used up |
| `POST /api/v1/login` | `email`, `password`, `device_id` | `200` with a `token` and the account |
| `POST /api/v1/logout` | The token | `204` |
| `POST /api/v1/account/delete` | The token, `password` | `204`: the account and its data are deleted permanently |

- **An account must be verified before it can log in.** In development, find its code in Mailpit, at http://localhost:8025. Mailpit shows only the emails sent by your own backend. Logging in to an unverified account answers `403` and emails a new code.
- **Resetting a password ends all the account's tokens**, so every phone has to log in again. It also verifies the account. Its code arrives in Mailpit too. The rules of both kinds of code are in `backend/app/Services/VerificationCodes.php`.
- **Deleting an account deletes everything that belongs to it**, in `backend/app/Services/AccountDeletion.php`. Every new table with a parent's or a child's data needs a foreign key with `cascadeOnDelete` that leads back to `users`, and a test that deleting the account empties it. The dev database is shared and a deletion can't be undone, so delete only test accounts that you created.
- Endpoints that need a log-in expect the token in the header `Authorization: Bearer <token>`.
- `device_id` is a random UUID that the app creates once and keeps. Logging in again with the same one ends that device's older token.
- The app keeps the token, the parent's name and email, and the `device_id` in the phone's secure storage (`mobile/lib/auth/session_store.dart`), never in ordinary settings. A fresh install starts logged out.
- `ApiClient` (`mobile/lib/api/api_client.dart`) adds the token to every request. New API classes use it, and never create their own Dio.

```sh
# After verifying the account
curl -i http://localhost:8000/api/v1/login -H 'Content-Type: application/json' \
  -d '{"email":"mona@example.com","password":"test-password","device_id":"11111111-1111-4111-8111-111111111111"}'
```

The fields, errors and limits are in [backend/openapi.yaml](backend/openapi.yaml). The dev database is shared, so test with made-up `@example.com` addresses only.

### Arabic and RTL

The app and the dashboard are in Arabic only and always run right to left, whatever the phone's language is. For every new screen:

- **Texts go in translation files**, never directly in a screen or a Blade view:

  | Project | Texts | Used as |
  |---|---|---|
  | `mobile/` | `lib/l10n/app_ar.arb` | `AppLocalizations.of(context).retry` |
  | `backend/` | `lang/ar/*.php` | `__('dashboard.title')` |

  Flutter generates `lib/l10n/app_localizations*.dart` from the ARB file on every `fvm flutter pub get` and build. They aren't committed. If the editor doesn't find a new text, run `fvm flutter pub get`.
- **Use start and end, not left and right.** In Flutter: `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start`. In Blade: Tailwind's `ms-`, `me-`, `ps-`, `pe-`, `text-start`, or CSS like `margin-inline-start`.
- **Show Western digits (0123)**, also in dates: `30 ديسمبر 2026`. In Flutter, format dates with `DateFormat` and the `ar` locale; `MyApp` turns off its Arabic-Indic digits. In Laravel, use Carbon's `translatedFormat`.

### App screens

New screens in `mobile/` reuse what the log-in and sign-up screens use:

- **Colors, text styles, spacing and corner radius:** `lib/theme/app_theme.dart`. Never write a color as a hex value in a screen.
- **Fields, buttons, message boxes, the 6-digit code field and the logo:** `lib/widgets/`.
- **Dialogs:** `showAppDialog` and `AppDialog` in `lib/widgets/app_dialog.dart`. The button for something that can't be undone is `PrimaryButton` with `destructive: true`.
- **A page with one short task,** such as entering a code: `StepLayout` in `lib/widgets/step_layout.dart`, with its resend button and its link back to log-in. `lib/screens/resend_countdown.dart` counts down to the next code.
- **Sending a form:** `lib/screens/form_submission.dart` checks the fields, ignores a second tap and shows the API's errors.
- **Who is logged in:** `sessionProvider` in `lib/auth/session_controller.dart`.
- **Texts** use neutral wording, for mothers and fathers (see *UI designs* in [tech-stack.md](specs/tech-stack.md#ui-designs)).

### CI

GitHub Actions runs the tests and lint of all three projects on every pull request to `main` and on every push to `main` ([ci.yml](.github/workflows/ci.yml)). The three checks are `backend`, `mobile` and `recommender`. They use the same Docker setup and Flutter version as your machine, so run the commands above before you push.

- A pull request with a failing check can't be merged. To see why it failed, open the pull request, click **Details** next to the check and open the failed step.
- CI needs no secrets and never connects to the shared database. Keep it that way.

**This repo is public.** Nothing private goes into commits, pull requests, issues or comments: no passwords, API keys or Supabase host and project ref.

### After pulling changes

- `composer.lock` or `package-lock.json` changed: run `composer install` or `npm install` (through `docker compose run --rm backend ...`).
- `pubspec.lock` changed: run `fvm flutter pub get`.
- `recommender/requirements.txt` changed: nothing to do. The service installs it on start.
- `.fvmrc` or `docker/` changed: run `fvm install` or `docker compose build`.
- `compose.yaml` changed: run `docker compose up -d backend`, which also starts new services.
- `backend/.env.example` changed: copy the new values into your `backend/.env`. Phase 1.3 changed these, so that emails go to Mailpit and the cache is in files:

  ```sh
  CACHE_STORE=file
  MAIL_MAILER=smtp
  MAIL_HOST=mailpit
  MAIL_PORT=1025
  MAIL_FROM_ADDRESS="no-reply@example.com"
  MAIL_FROM_NAME="نُمو"
  ```

### Rules that prevent conflicts

- Add or upgrade dependencies only with the tools (`composer require`, `npm install <pkg>`, `fvm flutter pub add`), and commit the lockfile in the same commit.
- If a lockfile conflicts in a merge, don't edit it by hand. Take the main branch's version, then run the same `require` / `add` command again.
- Changing a tool version (`.fvmrc`, `docker/`, an image tag) is its own small PR, so both developers switch together.
- Never commit a `.env` file. Add new settings to the matching `.env.example`.
- **Shared dev database** (full rules in [tech-stack.md](specs/tech-stack.md#database-postgresql-supabase)):
  - Run `php artisan migrate:status` before every `migrate`. If it shows migrations that your branch doesn't have, the other developer migrated from their branch: talk before migrating.
  - Never run `migrate:fresh`, `migrate:reset`, `migrate:rollback` or `db:wipe` on it.
  - Migrations only add. Dropping or renaming something needs the other developer's agreement first.
  - Two guards in the code back these rules up. The commands above (and `migrate:refresh`) are blocked, and the tests refuse to run on anything but in-memory SQLite. Don't remove or bypass them.

### Troubleshooting

- **Laravel can't connect to the database:** in the Supabase dashboard, copy the connection string of the **Session pooler**, not the direct connection, into `backend/.env`. The direct connection may need IPv6, which Docker Desktop often lacks.
- **The database stopped answering after a quiet week:** Supabase pauses free projects after 1 week of inactivity. Open the project in the Supabase dashboard and click **Resume project**. The data stays.

## Team

- Tasneem Ali Awlad Al-Haj
- Montaha Ibrahim Harakat
