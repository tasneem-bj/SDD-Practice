# Validation: Phase 1.3 Email verification

The phase can be merged when every item below is true on a fresh clone of the `feature/1.3-email-verification` branch. Items marked **(both)** are checked on the iOS simulator (macOS) and the Android emulator (Windows). The others are checked once.

## Tests and lint

Run the backend commands from the repo root, and the `fvm` commands from `mobile/`.

- [x] **(both)** `docker compose run --rm backend php artisan test` passes, including the tests listed in plan.md, 3.5 and 3.6. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] **(both)** `fvm flutter test` passes, including the tests listed in plan.md, 5.3, 6.2 and 6.5. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] `docker compose run --rm backend ./vendor/bin/pint --test` passes. *Passed 2027-01-01.*
- [x] `fvm flutter analyze` reports no issues, and `fvm dart format --output=none --set-exit-if-changed lib test` exits without changes. *Passed 2027-01-01.*
- [x] The pull request's three checks, `backend`, `mobile` and `recommender`, pass. *Passed 2027-01-01 (#21).*
- [x] `docker compose run --rm backend php artisan migrate:status` lists `create_verification_codes_table` as `Ran`. *Passed 2027-01-01.*

## Setup for the manual checks

Copy the `MAIL_*` and `CACHE_STORE` values from `backend/.env.example` into `backend/.env`. Start the backend with `docker compose up backend`, open Mailpit at http://localhost:8025, then run `fvm flutter run` from `mobile/`. The database is shared, so use a made-up address that has no account yet, such as `tasneem-test-13@example.com`, and a test password that you use nowhere else.

## Main flows

- [x] **(both)** `docker compose up backend` also starts Mailpit, and http://localhost:8025 opens. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] **(both)** Sign-up opens the code screen, which shows the parent's email. One email with a 6-digit code arrives in Mailpit. *macOS: passed 2027-01-01. Windows: passed 2027-01-01. The first sign-up after a backend restart took 35 seconds, longer than the app waits (30 in debug builds); later ones took about 17.*
- [x] **(both)** Entering that code opens the logged-in screen, without asking for the password again. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] **(both)** A wrong code shows "الرمز غير صحيح." in the red box and empties the boxes. The right code then works. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] **(both)** "إعادة الإرسال" is off during the 01:00 countdown. After it, a tap shows "أرسلنا رمزًا جديدًا إلى بريدك." and a second email arrives. The first code no longer works, and the second does. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] **(both)** Sign up, close the app before entering the code, and wait a minute. Logging in with the right password opens the code screen and a new email arrives. Its code logs the parent in. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] **(both)** Copying a code and pasting it fills the six boxes. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] The back arrow on the code screen opens log-in, with the email filled in. *Passed 2027-01-01.*
- [x] Logging in to an unverified account with a wrong password shows "البريد أو كلمة المرور غير صحيحة", and no email arrives. *Passed 2027-01-01.*

## API details

Checked with `curl`, or in the app where the text shows there.

- [x] `/login` with the right password for an unverified account returns `403` with `email_unverified`, and no token. *Passed 2027-01-01.*
- [x] After 5 wrong codes, the right code returns `400` with `expired_code`. So does a code that is more than 10 minutes old. *Passed 2027-01-01, with a real code that was 33 minutes old.*
- [x] A second `/email/resend` within a minute returns `429` with the seconds left. *Passed 2027-01-01.*
- [x] `/email/resend` for an email with no account returns `204`, and no email arrives. *Passed 2027-01-01.*
- [x] With Mailpit stopped (`docker compose stop mailpit`), sign-up still opens the code screen within about 15 seconds, and after the countdown "إعادة الإرسال" shows "تعذّر إرسال الرمز. يرجى المحاولة مرة أخرى." With Mailpit started again, another tap works without waiting. *Passed 2027-01-01.*
- [x] A phone that was already logged in with an unverified account stays logged in. *Passed 2027-01-01, with `curl`: the API still accepts the token of an unverified account. The app only logs out when a token is refused.*

## Look

- [x] **(both)** The code screen and its red box match the Stitch screens in requirements.md in colors, font, spacing and layout, except for the differences in Decision 14. *macOS: passed 2027-01-01. Windows: passed 2027-01-01. The red box is the shared one from 1.2, with text at 15 px; this design has 14.*
- [x] **(both)** The number keyboard opens, the boxes fill from left to right, and the button can be reached with the keyboard open. *macOS: passed 2027-01-01. Windows: passed 2027-01-01.*
- [x] The email is in Arabic and right to left, its code reads left to right, and its subject has no code in it. *Passed 2027-01-01.*
- [x] Every new text in `mobile/lib/l10n/app_ar.arb` and `backend/lang/ar/` is neutral, with no command or ending that is only feminine or only masculine. *Passed 2027-01-01.*

## Secrets and privacy

- [x] In the database, `verification_codes` holds only a hash of the code, and the row is gone after the code is used. *Passed 2027-01-01.*
- [x] No code and no password appears in `backend/storage/logs/laravel.log`, in the backend's terminal or in the `fvm flutter run` output. *Passed 2027-01-01 for the log and the terminal. The app has no print or log statement, so `flutter run` has nothing to show.*
- [x] The app saves neither the password nor the code: only `session_store.dart` writes to the phone, and it hasn't gained a new value. *Passed 2027-01-01.*
- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing. *Passed 2027-01-01.*
- [x] No token, code, SMTP password or real email address appears in the changes: read `git diff main...HEAD`. *Passed 2027-01-01.*

## Docs

- [x] `backend/openapi.yaml` describes both new endpoints and every new error `code`. *Passed 2027-01-01.*
- [x] The README has the changes in plan.md, 7.1. *Passed 2027-01-01.*
