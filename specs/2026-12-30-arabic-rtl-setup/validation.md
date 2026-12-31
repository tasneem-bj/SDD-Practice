# Validation: Phase 0.5 Arabic & RTL setup

The phase can be merged when every item below is true on a fresh clone of the `feature/0.5-arabic-rtl-setup` branch. Items marked **(both)** are checked on Windows with the Android emulator, and on macOS with the iOS simulator.

## Tests and lint

- [ ] `cd mobile && fvm flutter test` passes, including `localization_test.dart` (RTL, Arabic on an English phone, Western digits).
- [ ] `cd mobile && fvm flutter analyze` and `fvm dart format --output=none --set-exit-if-changed lib test` report no issues.
- [ ] `docker compose run --rm backend php artisan test` passes, including `LocalizationTest`.
- [ ] `docker compose run --rm backend ./vendor/bin/pint --test` reports no issues.
- [ ] The pull request's three checks, `backend`, `mobile` and `recommender`, pass.

## App

Start the backend with `docker compose up backend`, then run `cd mobile && fvm flutter run`, with the emulator or simulator set to **English**.

- [ ] **(both)** The title is "فحص الخادم", and the screen shows "تم الاتصال بالخادم" and "قاعدة البيانات تعمل".
- [ ] **(both)** With the backend stopped, a restart of the app shows "تعذّر الاتصال بالخادم" and an "إعادة المحاولة" button. After starting the backend again, tapping the button shows "تم الاتصال بالخادم".
- [ ] **(both)** Arabic letters are joined and read from right to left, with no empty boxes and no English text on the screen.
- [ ] On Android, the screen title is on the right side of the app bar. (iOS centers it.)

## Dashboard

- [ ] **(both)** http://localhost:8000 shows the heading "لوحة التحكم — متابعة صحة الطفل", aligned to the right, and today's date with an Arabic month name and Western digits.
- [ ] `curl -s http://localhost:8000 | grep '<html'` shows `lang="ar"` and `dir="rtl"`.
- [ ] The page is still in Arabic with `APP_LOCALE=en` in `backend/.env`.
- [ ] `curl -i http://localhost:8000/api/v1/health` still returns 200 with `{"status":"ok","database":"ok"}`.

## Texts in the right place

- [ ] `git grep -nP "[\x{0600}-\x{06FF}]" -- mobile/lib backend/resources/views backend/app` finds Arabic only in `mobile/lib/l10n/app_ar.arb`.
- [ ] `git grep -nE "EdgeInsets\.only|Alignment\.(centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)|TextAlign\.(left|right)" -- mobile/lib` returns nothing.
- [ ] `git ls-files mobile/lib/l10n` lists only `app_ar.arb`.

## Secrets and privacy

- [ ] The page at `/` shows no user data, settings or version numbers.
- [ ] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.

## Docs

- [ ] The README has the *Arabic and RTL* section with the rules in plan.md, 3.1.
