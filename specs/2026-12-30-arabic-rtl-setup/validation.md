# Validation: Phase 0.5 Arabic & RTL setup

The phase can be merged when every item below is true on a fresh clone of the `feature/0.5-arabic-rtl-setup` branch. Items marked **(both)** are checked on Windows with the Android emulator, and on macOS with the iOS simulator.

## Tests and lint

- [x] `cd mobile && fvm flutter test` passes, including `localization_test.dart` (RTL, Arabic on an English phone, Western digits). *Passed 2026-12-30.*
- [x] `cd mobile && fvm flutter analyze` and `fvm dart format --output=none --set-exit-if-changed lib test` report no issues. *Passed 2026-12-30.*
- [x] `docker compose run --rm backend php artisan test` passes, including `LocalizationTest`. *Passed 2026-12-30.*
- [x] `docker compose run --rm backend ./vendor/bin/pint --test` reports no issues. *Passed 2026-12-30.*
- [ ] The pull request's three checks, `backend`, `mobile` and `recommender`, pass.

## App

Start the backend with `docker compose up backend`, then run `cd mobile && fvm flutter run`, with the emulator or simulator set to **English**.

- [ ] **(both)** The title is "فحص الخادم", and the screen shows "تم الاتصال بالخادم" and "قاعدة البيانات تعمل". *Android: open. The title is right, but the health endpoint took 4–7 s on 2026-12-30 (about 4 s to connect to Supabase), over the 5 s limit, so the app showed "تعذّر الاتصال بالخادم".*
- [ ] **(both)** With the backend stopped, a restart of the app shows "تعذّر الاتصال بالخادم" and an "إعادة المحاولة" button. After starting the backend again, tapping the button shows "تم الاتصال بالخادم". *Android: open. The unreachable screen and the button were seen with the network off; the connected state after the tap was not, for the same reason.*
- [ ] **(both)** Arabic letters are joined and read from right to left, with no empty boxes and no English text on the screen. *Android: passed 2026-12-30 on the "server unreachable" screen.*
- [x] On Android, the screen title is on the right side of the app bar. (iOS centers it.) *Passed 2026-12-30.*

## Dashboard

- [ ] **(both)** http://localhost:8000 shows the heading "لوحة التحكم — متابعة صحة الطفل", aligned to the right, and today's date with an Arabic month name and Western digits. *Windows: passed 2026-12-30.*
- [x] `curl -s http://localhost:8000 | grep '<html'` shows `lang="ar"` and `dir="rtl"`. *Passed 2026-12-30.*
- [x] The page is still in Arabic with `APP_LOCALE=en` in `backend/.env`. *Passed 2026-12-30.*
- [x] `curl -i http://localhost:8000/api/v1/health` still returns 200 with `{"status":"ok","database":"ok"}`. *Passed 2026-12-30.*

## Texts in the right place

- [x] `git grep -nP "[\x{0600}-\x{06FF}]" -- mobile/lib backend/resources/views backend/app` finds Arabic only in `mobile/lib/l10n/app_ar.arb`. *Passed 2026-12-30.*
- [x] `git grep -nE "EdgeInsets\.only|Alignment\.(centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)|TextAlign\.(left|right)" -- mobile/lib` returns nothing. *Passed 2026-12-30.*
- [x] `git ls-files mobile/lib/l10n` lists only `app_ar.arb`. *Passed 2026-12-30.*

## Secrets and privacy

- [x] The page at `/` shows no user data, settings or version numbers. *Passed 2026-12-30.*
- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing. *Passed 2026-12-30.*

## Docs

- [x] The README has the *Arabic and RTL* section with the rules in plan.md, 3.1. *Passed 2026-12-30.*
