# Changelog

All notable changes to this project, newest first.

## 2027-01-02

- Parents can delete their account permanently. "حذف الحساب" under log-out opens a dialog that asks for the password. After the deletion, log-in opens with the message "تم حذف الحساب نهائياً" (phase 1.5, #24)
- A deletion removes the account, its codes and its log-ins on every phone at once, and can't be undone. The same email can sign up again right away, as a new, empty account (phase 1.5, #24)
- The API has a new endpoint, `POST /api/v1/account/delete`. After 5 wrong passwords within a minute, it blocks that account's deletion until the minute is over (phase 1.5, #24)
- Rule for later phases: every new table with a parent's or a child's data needs a foreign key with `cascadeOnDelete` that leads back to `users`, and a test that deleting the account empties it (phase 1.5, #24)
- New dialogs in the app can reuse `AppDialog`, and `PrimaryButton` has a coral version for permanent deletions (phase 1.5, #24)
- After pulling, run `fvm flutter pub get` in `mobile/` to generate the new Arabic texts; without it the app doesn't compile (phase 1.5, #24)
- Phase 1.5 passed validation on macOS (iOS simulator) and Windows (Android emulator) (phase 1.5, #24)
- The roadmap says that Tasneem owns phase 1.5, and that 1.9 builds the "حسابي" screen, which replaces the temporary logged-in screen (replan, #24)
- Parents can reset a forgotten password. "نسيت كلمة المرور؟" on the log-in screen leads to three short steps: the email, the 6-digit code that Laravel sends, and the new password. The last screen always shows the 8-character minimum (phase 1.4, #23)
- A reset logs out every phone of the account, so someone who knew the old password loses access. It also confirms the email of an account that wasn't verified yet (phase 1.4, #23)
- An email with no account gets a clear message on the first step, and no code is sent. Phase 1.8 will refuse deactivated accounts in the same place (phase 1.4, #23)
- The API has three new endpoints: `POST /api/v1/password/forgot`, `/password/check-code` and `/password/reset`. The code is checked on its own screen and again on save, and only saving uses it up (phase 1.4, #23)
- Reset codes follow the same rules as email verification codes, which now live in one service, `VerificationCodes`. The one-per-minute and 5-per-hour limits are counted separately for each kind (phase 1.4, #23)
- New app screens with one short task can reuse `StepLayout` and the resend countdown (phase 1.4, #23)
- Phase 1.4 passed validation on macOS (iOS simulator) and Windows (Android emulator) (phase 1.4, #23)
- The roadmap says that Montaha owns phase 1.4, and that 1.8 also refuses password resets for deactivated accounts (replan, #23)

## 2027-01-01

- New accounts must confirm their email. After sign-up, Laravel emails a 6-digit code, and the app opens a screen to enter it. After the right code, the app logs in by itself (phase 1.3, #21)
- Log-in is refused for an unverified account, with the right password too. Laravel then emails a new code, and the app opens the code screen. Older test accounts also need a code at their next log-in; phones already logged in stay logged in (phase 1.3, #21)
- The API has two new endpoints, `POST /api/v1/email/verify` and `/email/resend`. Neither shows whether an unknown email has an account (phase 1.3, #21)
- A code lasts 10 minutes, stops working at the 5th wrong attempt, and is stored only as a hash. Each email address gets at most one code per minute and 5 per hour (phase 1.3, #21)
- During development, emails go to Mailpit, a local inbox at http://localhost:8025 that starts with the backend. Nothing reaches a real address (phase 1.3, #21)
- After pulling, copy `CACHE_STORE=file` and the `MAIL_*` values from `backend/.env.example` into `backend/.env`, then run `docker compose up -d backend`. The cache is now in files during development, because counting the limits in the shared database made sign-up slow (phase 1.3, #21)
- The shared database has a new table for the codes, `verification_codes`. It is already migrated (phase 1.3, #21)
- The app has a shared 6-digit code field that accepts pasted codes and Arabic digits. Password reset (1.4) will use it too (phase 1.3, #21)
- Phase 1.3 passed validation on macOS (iOS simulator) and Windows (Android emulator) (phase 1.3, #21)
- The roadmap says that Tasneem owns phase 1.3 (replan)

## 2026-12-31

- Parents can register, log in and log out through the API: `POST /api/v1/register`, `/login` and `/logout`, with Laravel Sanctum tokens. Each phone has one token, which lasts until log-out. The app's screens for this come in phase 1.2 (phase 1.1, #19)
- The shared database has a new table for the tokens, `personal_access_tokens`. After pulling, run `composer install`, because Sanctum is a new package (phase 1.1, #19)
- Passwords need at least 8 characters. One over 72 bytes (72 English or 36 Arabic letters) is refused with a clear message, because the rest of it would be ignored without warning (phase 1.1, #19)
- Guessing passwords is limited: 5 failed log-ins per minute for each email and IP address. Log-in gives the same answer for a wrong password and an unknown email (phase 1.1, #19)
- Every API error is JSON with an Arabic message, and log-in errors also have a fixed `code` for the app to check. Field names in validation messages are in Arabic too (phase 1.1, #19)
- The roadmap says that the sign-up (1.2) and new-password (1.4) screens show the 8-character minimum, and that Tasneem owns phase 1.1 (replan, #19)
- Phase 1.1 passed validation on macOS and Windows (phase 1.1, #19)
- Parents can sign up, log in and log out in the app. After sign-up, the app logs in by itself. A temporary screen shows the parent's name and a log-out button until the home screen comes in 2.5 (phase 1.2, #20)
- The sign-up screen shows the 8-character password minimum before the parent submits the form, and both screens check the fields before calling the API (phase 1.2, #20)
- The app stays logged in after it is closed. The token, the parent's name and email, and the `device_id` are in the phone's secure storage, and the password is never saved. A reinstalled app starts logged out, also on iOS (phase 1.2, #20)
- Log-out always works on the phone, even without internet. If the server refuses the token, the app goes back to log-in (phase 1.2, #20)
- New app screens reuse the colors, text styles and widgets of the Stitch designs, in `mobile/lib/theme/` and `mobile/lib/widgets/`. The Tajawal font ships inside the app. The temporary health-check screen is gone (phase 1.2, #20)
- The app's texts use neutral wording, for mothers and fathers, even where a Stitch design differs. The API's message for too many log-in attempts changed too (phase 1.2, #20)
- Debug builds wait 30 seconds for the API, because Docker on Windows reads Laravel's files slowly. Release builds wait 15 seconds (phase 1.2, #20)
- After pulling, run `fvm flutter pub get`: the app has new packages, including Riverpod and secure storage (phase 1.2, #20)
- Phase 1.2 passed validation on macOS (iOS simulator) and Windows (Android emulator) (phase 1.2, #20)

## 2026-12-30

- The API has its first endpoint, `GET /api/v1/health`: it answers 200 when Laravel and the database are up, and 503 when the database doesn't answer. It is public and never shows error details (phase 0.3, #12)
- The Flutter app calls the Laravel API for the first time: a temporary screen, replacing the counter demo, shows whether the server and the database are reachable, with a Retry button when they aren't (phase 0.3, #12)
- The app finds the developer's machine by itself on the Android emulator and the iOS simulator; a phone on Wi-Fi needs `--dart-define=API_BASE_URL=...`, as the README explains. Plain HTTP is allowed only in Android debug builds and for local addresses on iOS (phase 0.3, #12)
- The API contract starts in `backend/openapi.yaml`; later phases add their endpoints to it (phase 0.3, #12)
- Phase 0.3 passed validation on macOS (iOS simulator) and Windows (Android emulator) (phase 0.3)
- GitHub Actions runs the tests and lint of all three projects on every pull request to `main` and every push to `main`, with the same Docker setup and Flutter version as our machines. It uses no secrets and never touches the shared database (phase 0.4, #14)
- The Python service has its first linter: Ruff checks both lint and formatting. CI also checks the Dart formatting (phase 0.4, #14)
- The repo is public, after a scan of the git history and the pull requests found no secrets. Nothing private goes into commits, pull requests, issues or comments (phase 0.4)
- `main` is protected: changes go through a pull request, and GitHub refuses the merge until the `backend`, `mobile` and `recommender` checks pass, for admins too. A temporary pull request with failing tests proved it (phase 0.4, #15)
- The README lists the lint commands and explains CI (phase 0.4, #14)
- Phase 0.4 passed validation on macOS and Windows (phase 0.4)
- The app and the dashboard are in Arabic and run right to left, even on a phone set to another language. App texts live in `mobile/lib/l10n/app_ar.arb` and Laravel's in `backend/lang/ar/`, never directly in a screen (phase 0.5, #17)
- Laravel's validation, log-in and password messages are in Arabic, for the API too. A test fails if a Laravel upgrade adds a message without an Arabic translation (phase 0.5, #17)
- The dashboard has its base RTL layout, and a temporary Arabic page replaces Laravel's welcome page at `/` (phase 0.5, #17)
- Dates and numbers show Western digits (0123) everywhere (phase 0.5, #17)
- The app waits 15 seconds for the health check instead of 5, because connecting to Supabase alone can take several seconds (phase 0.5, #17)
- The README has the rules for Arabic texts and RTL layouts, which every new screen follows (phase 0.5, #17)
- Phase 0.5 passed validation on macOS (iOS simulator) and Windows (Android emulator), which completes Stage 0 (phase 0.5)
- The Flutter app will use Riverpod (`flutter_riverpod`) for state shared between screens and for data from the API; `setState` stays fine inside a single widget. Only the specs change for now: the package is added in phase 1.2 (replan)

## 2026-12-29

- The repo now holds three projects: the Laravel 12 API and admin app in `backend/`, the Flutter app for iOS and Android in `mobile/`, and the FastAPI meal-recommendation service in `recommender/`. Each one runs locally and has a passing sample test (phase 0.1, #7)
- Laravel and Python run in Docker (PHP 8.4, Python 3.11), and Flutter is pinned to 3.47.9 with FVM, so both developers use the same versions on macOS and Windows. Library versions are locked by committed lockfiles and an exact-version `requirements.txt` (phase 0.1, #7)
- Laravel tests use Pest instead of PHPUnit (phase 0.1, #7)
- Until the database is connected, Laravel stores sessions and cache in files, so a fresh clone runs without a database (phase 0.1, #7)
- `fvm install` no longer changes `.fvmrc` or the VS Code settings, so `git status` stays clean after setup (phase 0.1, #7)
- Phase 0.1 passed validation on macOS (iOS simulator) and Windows (Android emulator) (phase 0.1, #8)
- Laravel connects to the shared Supabase dev database through the Session pooler, always over SSL. The first migration has run and created the users, sessions, cache and jobs tables; from now on, changing them takes a new migration (phase 0.2, #10)
- Sessions and cache moved from files to the database, so the Laravel pages now need the `DB_*` values in `backend/.env`. The README lists them and where to find them (phase 0.2, #10)
- Laravel feature tests run the real migrations on in-memory SQLite and never touch the shared database (phase 0.2, #10)
- Two guards protect the shared database: the tests refuse to run on anything but in-memory SQLite, and `migrate:fresh`, `migrate:reset`, `migrate:rollback`, `migrate:refresh` and `db:wipe` are blocked (phase 0.2, #10)
- The Supabase Data API is off, so tables can only be reached through Laravel (phase 0.2)
- Phase 0.2 passed validation on macOS and Windows (phase 0.2)

## 2026-12-28

- Nutrition now comes before growth tracking: Nutrition is Stage 4 (phases 4.1–4.6) and Growth Tracking is Stage 5 (phases 5.1–5.7). Entries before this date use the old numbers (replan)
- Parents get an in-app notification log, including notifications not delivered to the phone (new phase 3.10, replan)
- Clearer outcomes for three phases: the admin's user list has search and a status filter (phase 1.8), the WHO data includes weight-for-length/height (phase 5.1), and parents can correct or delete a measurement (phase 5.3) (replan)
- A device token belongs to the phone, not the person: it moves to the account that logs in, and is deleted on log-out (replan)
- The mission states that no parent can reach another parent's data and that admins never see children's health data; premature babies and a support or contact system are out of scope for now (replan)
- The README shows the medical disclaimer at the top and has a Troubleshooting section for Supabase connection problems and paused projects (replan)
- Smaller spec fixes: a device token is stored per device, linked to the account logged in on it; viewing a user in the admin dashboard doesn't show the children's health data (phase 1.8); a Laravel seeder loads the initial allergy list (phase 2.9); the allergy step joins the add-child flow, as in the design, and allergies can be edited from the child profile (phase 2.10) (replan)

## 2026-12-25

- Authentication goes back to Laravel Sanctum for parents and admins: token auth in the mobile app (one token per device), session auth in the admin dashboard, and 6-digit email codes for verification and password reset, generated by Laravel and sent over SMTP. Supabase is the PostgreSQL database only; roadmap phases 1.1–1.8 updated to match (replan)
- Log-in is refused, with a clear message, for unverified accounts (phase 1.3) and deactivated accounts (phase 1.8); admins can also delete a user after a confirmation step (phase 1.8); new phase 1.9 lets parents edit their name, with the email read-only (replan)
- New Stage 2 phases for the child screens: a simple home screen (empty state with an "add child" button, then the children row), the "My children" list with the active child marked, the unified child profile, and editing and deleting a child (2.5–2.8); the later Stage 2 phases are renumbered 2.9–2.12, and phase 7.1 now completes the home screen with its cards (replan)
- Stage 5 notes the nutrition rules decided in the use cases: suggestions are for new foods only, cross allergies hide meals too, nutrition covers 6 to 36 months, and a message replaces an empty suggestion list. A rejected food comes back after 7 days, or after 90 days at the 10th rejection (phase 5.3). The Python service now gets the safe foods with their properties and returns each one with a short reason for suggesting it (replan)
- Stage 3 notes that the vaccination model (visits and doses, their wording and the rescheduling rules) will be decided in the Stage 3 specs (replan)
- The backend uses Laravel 12 instead of Laravel 13, still on PHP 8.4; the Docker setup doesn't change (phase 0.1, replan)
- The Google Stitch designs are the visual reference for the Flutter app and the admin dashboard; the `feature-spec` and `implement` skills read the matching screens for any phase with UI, and the README explains how each developer connects Stitch with their own API key, never committed (replan)
- Only one Stitch project is used for the designs: "Remix of Arabic Baby Care Onboarding App Edited" (`14292862199377992446`), never the shared Arabic Baby Care Onboarding App or any other project with a similar name. Each phase with UI lists its screens, with their names, screen IDs and this project ID, in its requirements.md (replan)

## 2026-12-24

- Authentication moves from Laravel Sanctum to Supabase Auth for parents and admins; roadmap phases 1.1–1.8 updated to match (replan)
- Development uses one shared Supabase dev database with migration rules (check `migrate:status` first, no `migrate:fresh` or rollbacks, migrations only add); automated tests use in-memory SQLite (replan)
- Roadmap phases and plan task groups get an owner (Tasneem, Montaha or Both); the `implement` skill builds only the developer's own groups (replan)
- Team member's name corrected to Montaha
- Workflow skills for the spec-driven process: `feature-spec`, `implement`, `validate` (with changelog updates and merging through a PR) and `replan`; `feature-spec` and `implement` sync with `main` first
- Shared dev environment for macOS and Windows: Laravel and the Python service run in Docker Compose (PHP 8.4, Composer 2, Node 24, Python 3.11), Flutter is pinned with FVM, and line endings are kept as LF (#1)
- Phase 0.1 spec (project skeletons), with PHP 8.4 chosen for Laravel 13
- Project mission, tech stack and roadmap
