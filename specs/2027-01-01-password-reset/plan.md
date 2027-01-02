# Plan: Phase 1.4 Password reset

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

Groups 1 and 2 (backend) are done in order. Group 3 needs only the endpoints as described in requirements.md, so it can start before group 2 is finished. Groups 4 and 5 need group 3. There is no migration and no new package. Run the `docker compose` commands from the repo root, and the `fvm` commands from `mobile/`.

## 1. Shared code service

Owner: Montaha

1.1 [x] Add `RESET_PASSWORD = 'reset_password'` to the model `VerificationCode`.
1.2 [x] Move the code rules out of `backend/app/Services/EmailVerification.php` into a new `backend/app/Services/VerificationCodes.php`, where each method takes the purpose: the limits (counted per purpose), sending and saving a code, and checking one with its row locked. Checking a right code doesn't delete it: the caller decides. `EmailVerification` keeps its public methods and uses the new service.
1.3 [x] Run `docker compose run --rm backend php artisan test`. `EmailVerificationTest`, `LoginTest` and `RegisterTest` must pass without changes.
1.4 [x] Add the email `ResetPasswordCode`, with the same look as `VerifyEmailCode`: both use one pair of views, which takes its texts from the email. Add its texts to `backend/lang/ar/emails.php`:
  - subject: "رمز استعادة كلمة المرور في نُمو", with no code in it
  - intro: "رمز استعادة كلمة المرور:"
  - ignore: "يمكن تجاهل هذه الرسالة إن لم تُطلب استعادة كلمة المرور. كلمة المرور الحالية لن تتغير."

## 2. Endpoints

Owner: Montaha

2.1 [ ] Add `backend/app/Services/PasswordReset.php`: send a code, check a code, and reset. Before sending, one method refuses an email with no account, before the limits count (Decision 4). Its comment says that 1.8 adds deactivated accounts there. Reset does everything in Decision 8 in one transaction.
2.2 [ ] Move the password rule of `RegisterRequest` (8 characters, 72 bytes) to one place that the reset request also uses.
2.3 [ ] Add `POST /password/forgot`, `/password/check-code` and `/password/reset`, with their form requests (email in lowercase, `code` exactly 6 digits), controllers and routes. Add the message of `account_not_found` to `backend/lang/ar/auth.php`. Give each endpoint its own limit of 10 requests per minute for each IP address.
2.4 [ ] Add `backend/tests/Feature/Auth/PasswordResetTest.php`, with `Mail::fake()`. It checks that:
  - forgot sends one email with a 6-digit code, and the table holds only its hash
  - forgot returns `404` `account_not_found` for an unknown email, sends nothing, and answers the same on a second try within the minute
  - check-code returns `204` for the right code, which still works for reset afterwards
  - reset changes the password: the new one logs in, the old one returns `401`
  - reset deletes all the account's tokens, and no other account's
  - reset verifies an unverified account and deletes its `verify_email` code; log-in then works
  - the code can't be used twice
  - wrong attempts on check-code and reset count together; the 5th returns `expired_code`, and so does the right code after it
  - a code works just before 10 minutes and returns `expired_code` after, also when check-code accepted it earlier
  - a `verify_email` code doesn't reset a password, and a `reset_password` code doesn't verify an email
  - a new code replaces the old one
  - check-code and reset return `invalid_code` for an unknown email
  - a second code within a minute, and the 6th within an hour, return `429`; a verification code sent just before doesn't count
  - the 11th request in a minute from one IP address returns `429`, on each endpoint
  - when sending fails, forgot returns `503`, the next try isn't limited, and the code isn't in the log
  - a password of 7 characters or over 72 bytes returns `422` in Arabic, and the code still works afterwards
  - the email's capitals don't matter, and other missing or malformed fields return `422`
2.5 [ ] Add the three endpoints to `backend/openapi.yaml`.
2.6 [ ] Run `docker compose run --rm backend php artisan test` and `docker compose run --rm backend ./vendor/bin/pint --test`. Both must pass.

## 3. App: API and shared parts

Owner: Montaha

3.1 [ ] Add `forgotPassword`, `checkResetCode` and `resetPassword` to `lib/api/auth_api.dart`, with tests of each path and body in `test/api/auth_api_test.dart`. Update `test/support/fake_api.dart`.
3.2 [ ] Move what the new screens share with `lib/screens/verify_email_screen.dart` into their own files: the round icon with title and text, the card, and the resend countdown. The verification screen looks and behaves as before, and its tests pass without changes.
3.3 [ ] Add the texts to `lib/l10n/app_ar.arb`, in neutral wording, and run `fvm flutter pub get`. Add any missing design color to `lib/theme/app_theme.dart`.

## 4. App: email and code screens

Owner: Montaha

4.1 [ ] Add `lib/screens/reset_email_screen.dart`, using `FormSubmission`: it checks the email as log-in does and calls `/password/forgot`. It opens the code screen only on success. Any refusal shows the API's message in the red box.
4.2 [ ] Add `lib/screens/reset_code_screen.dart`, with the shared `CodeField`:
  - fewer than 6 digits shows a message and sends nothing
  - a refused code shows the red box and empties the field
  - after `expired_code`, the main button is "إعادة الإرسال" (Decision 13)
  - the countdown starts at 01:00 when the screen opens and after each new code, but not after a failed one
4.3 [ ] `lib/screens/login_screen.dart`: add the "نسيت كلمة المرور؟" link, which passes on the typed email. On return, log-in has the email filled in, an empty password and no old message.
4.4 [ ] Add tests for both screens, and update the log-in tests. They check the points above, and that:
  - `account_not_found`, another refusal with its own `code` and message (as 1.8 will add), a `429`, `503` or missing connection shows in the red box, and the email screen stays open
  - going back from the code screen opens the email screen with the email still there
  - "العودة إلى تسجيل الدخول" leads to log-in from each screen

## 5. App: new password screen

Owner: Montaha

5.1 [ ] Add `lib/screens/new_password_screen.dart`: the two password fields (`AutofillHints.newPassword`), the one-line checklist, and "حفظ". The email and the code are passed in memory only.
5.2 [ ] Add the success dialog (Decision 11).
5.3 [ ] Add its tests. They check that:
  - the minimum is visible before typing, and its mark changes at the 8th character
  - a short, too long or unequal password shows its message under the field and sends nothing
  - save sends the email, the code and the password, then shows the dialog
  - the dialog's button and the back gesture lead to log-in with the email filled in; a tap outside does nothing
  - `invalid_code` and `expired_code` return to the code screen, with the message shown there
  - other errors stay in the red box, and the typed passwords stay
5.4 [ ] Add the three screens and the dialog to `test/screens/small_screens_test.dart`, also with errors: no overflow at 320×568, or at 390×844 with text at 200%.
5.5 [ ] Run `fvm dart format lib test`, `fvm flutter analyze` and `fvm flutter test`. All must pass.

## 6. Docs and wrap-up

Owner: Montaha (6.1–6.3), Tasneem (6.4)

6.1 [ ] Update the root `README.md`: the three endpoints in *API log-in*, with where to find the code and that a reset ends all tokens; the new shared parts in *App screens*.
6.2 [ ] Check that no `.env` file, token, code, password or real email address is tracked by git.
6.3 [ ] Go through [validation.md](validation.md) on Windows with the Android emulator and tick its items.
6.4 [ ] On macOS with the iOS simulator, check the **(both)** items.
