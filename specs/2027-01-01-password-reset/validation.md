# Validation: Phase 1.4 Password reset

The phase can be merged when every item below is true on a fresh clone of the `feature/1.4-password-reset` branch. Items marked **(both)** are checked on the Android emulator (Windows) and the iOS simulator (macOS). The others are checked once.

## Tests and lint

Run the backend commands from the repo root, and the `fvm` commands from `mobile/`.

- [ ] **(both)** `docker compose run --rm backend php artisan test` passes, including the tests listed in plan.md, 2.4.
- [ ] **(both)** `fvm flutter test` passes, including the tests listed in plan.md, 3.1, 4.4, 5.3 and 5.4.
- [ ] `docker compose run --rm backend ./vendor/bin/pint --test` passes.
- [ ] `fvm flutter analyze` reports no issues, and `fvm dart format --output=none --set-exit-if-changed lib test` exits without changes.
- [ ] The pull request's three checks, `backend`, `mobile` and `recommender`, pass.
- [ ] The phase adds no migration: `git diff --stat main...HEAD -- backend/database/migrations` prints nothing.

## Setup for the manual checks

Start the backend with `docker compose up backend`, open Mailpit at http://localhost:8025, then run `fvm flutter run` from `mobile/`. The database is shared, so use your own made-up address, such as `montaha-test-14@example.com`, and test passwords that you use nowhere else. Sign up and verify the account first.

## Main flows

- [ ] **(both)** With an email typed on log-in, "نسيت كلمة المرور؟" opens the email screen with that email filled in.
- [ ] **(both)** "إرسال الرمز" opens the code screen, and one email with a 6-digit code arrives in Mailpit.
- [ ] **(both)** An email with no account shows "لا يوجد حساب بهذا البريد الإلكتروني." in the red box. The email screen stays open, and no email arrives. Correcting the address and sending again works at once.
- [ ] **(both)** The code screen says "أرسلنا رمزاً إلى بريدك", followed by the parent's email.
- [ ] **(both)** A wrong code shows "الرمز غير صحيح." in the red box and empties the boxes. The right code then opens the new password screen.
- [ ] **(both)** "8 أحرف على الأقل" is visible before typing. Its mark turns mint at the 8th character.
- [ ] **(both)** Two different passwords show "كلمتا المرور غير متطابقتين" under the second field.
- [ ] **(both)** "حفظ" with two equal passwords shows the dialog "تم تغيير كلمة المرور بنجاح". Its button opens log-in with the email filled in.
- [ ] **(both)** The new password logs in. The old one shows "البريد أو كلمة المرور غير صحيحة".
- [ ] **(both)** Resending is off during the 01:00 countdown. After it, a tap shows "أرسلنا رمزًا جديدًا إلى بريدك." and a second email arrives. The first code no longer works, and the second does.
- [ ] **(both)** After 5 wrong codes, the message is "انتهت صلاحية الرمز. يمكن طلب رمز جديد." and the main button is "إعادة الإرسال". After a new code, "تأكيد" is back and the new code works.
- [ ] **(both)** The phone's back gesture on the code screen returns to the email screen. "العودة إلى تسجيل الدخول" leads to log-in from all three screens.
- [ ] Sign up with a new address and don't enter its code. Reset the password of that account: log-in with the new password opens the logged-in screen, without another code.
- [ ] Open the new password screen and wait until the code is over 10 minutes old. "حفظ" returns to the code screen with the expired message.

## API details

Checked with `curl`.

- [ ] Get two tokens with two different `device_id` values, then reset the password. `POST /logout` returns `401` with `unauthenticated` for both tokens.
- [ ] `/password/forgot` for an email with no account returns `404` with `account_not_found`, and no email arrives. `/password/check-code` for it returns `400` with `invalid_code`.
- [ ] A second `/password/forgot` within a minute returns `429` with the seconds left.
- [ ] `/password/reset` with a 7-character password returns `422` with an Arabic message. The same code with a valid password then returns `204`.
- [ ] Sending the same reset a second time returns `400` with `invalid_code`.
- [ ] With Mailpit stopped (`docker compose stop mailpit`), `/password/forgot` for an existing account returns `503` with `email_not_sent`. With Mailpit started again, another try works without waiting.
- [ ] The verification flow from 1.3 still works: a new account gets its code and can log in after entering it.

## Look

- [ ] **(both)** The log-in link, the three screens and the dialog match the Stitch screens in requirements.md in colors, font, spacing and layout, except for the differences in Decision 14.
- [ ] **(both)** With the keyboard open, the button of each screen can be reached by scrolling.
- [ ] The email is in Arabic and right to left, its code reads left to right, and its subject has no code in it.
- [ ] Every new text in `mobile/lib/l10n/app_ar.arb` and `backend/lang/ar/` is neutral, with no command or ending that is only feminine or only masculine.

## Secrets and privacy

- [ ] In the database, `verification_codes` holds only a hash of the code, and the row is gone after the reset.
- [ ] No code and no password appears in `backend/storage/logs/laravel.log`, in the backend's terminal or in the `fvm flutter run` output.
- [ ] The app saves neither the code nor the password: only `session_store.dart` writes to the phone, and it hasn't gained a new value.
- [ ] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.
- [ ] No token, code, password or real email address appears in the changes: read `git diff main...HEAD`.

## Docs

- [ ] `backend/openapi.yaml` describes the three endpoints and every error in requirements.md.
- [ ] The README has the changes in plan.md, 6.1.
