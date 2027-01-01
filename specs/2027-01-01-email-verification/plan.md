# Plan: Phase 1.3 Email verification

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

Groups 1–4 (backend) are done in order. Group 5 needs only the endpoints as described in requirements.md, so it can start before group 4. Group 6 needs group 5. Run the `docker compose` commands from the repo root, and the `fvm` commands from `mobile/`.

## 1. Mailpit and mail settings

Owner: Tasneem

1.1 [x] Add the service `mailpit` to `compose.yaml`: image `axllent/mailpit` with an exact version tag (v1.35.1 is the latest on 2027-01-01), and its web page on `127.0.0.1:8025:8025`. The SMTP port, 1025, isn't published: only Laravel uses it. Add `depends_on: [mailpit]` to `backend`, so that `docker compose up backend` starts both.
1.2 [x] In `backend/.env.example`, set `MAIL_MAILER=smtp`, `MAIL_HOST=mailpit`, `MAIL_PORT=1025`, `MAIL_FROM_ADDRESS="no-reply@example.com"` and `MAIL_FROM_NAME="نُمو"`. Make the same change in your own `backend/.env`. In `backend/config/mail.php`, set the SMTP `timeout` to 10 seconds.
1.3 [x] Check that CI still passes with the new service: `docker compose run` also starts Mailpit there. The tests use the `array` mailer and never send to it.
1.4 [x] Set `CACHE_STORE=file` in `backend/.env.example` and in your own `backend/.env` (Decision 15, added during implementation).

## 2. Codes

Owner: Tasneem

2.1 [x] Add the migration `create_verification_codes_table`: `user_id` (deleted with the account), `purpose`, `code_hash`, `attempts` (starts at 0), `expires_at` and the timestamps, with a unique index on `user_id` and `purpose`. Don't run it on the shared database yet (group 4).
2.2 [x] Add the model `VerificationCode`, with `code_hash` hidden.
2.3 [x] Add the email `VerifyEmailCode`: an Arabic, right-to-left Blade view and a plain-text version. It shows the code left to right, says that it lasts 10 minutes, and ends with "يمكن تجاهل هذه الرسالة إن لم يُطلب إنشاء حساب." Its texts go in `backend/lang/ar/emails.php`. The subject has no code in it.
2.4 [x] Add `backend/app/Services/EmailVerification.php`, the one place that sends and checks codes:
  - `send`: applies the limits in Decision 7, replaces the row, and sends the email. If sending fails, it logs the error without the code and gives the attempt back (Decision 9)
  - `verify`: in one transaction that locks the row, checks the expiry and the 5 attempts, counts a wrong attempt, or sets `email_verified_at` and deletes the row

## 3. Endpoints

Owner: Tasneem

3.1 [x] Add `POST /email/verify` and `POST /email/resend`, with their form requests (email in lowercase, `code` exactly 6 digits), controllers and routes. Give each its own limit of 10 requests per minute for each IP address.
3.2 [x] `RegisterController`: send a code after creating the account. The answer stays the same.
3.3 [x] `LoginController::ensureCanLogIn`: for an unverified account, send a code and answer `403` `email_unverified`. Update its comment, which announces this phase.
3.4 [x] Add the texts to `backend/lang/ar/auth.php`, and the Arabic name of `code` to `attributes` in `backend/lang/ar/validation.php`.
3.5 [x] Add `backend/tests/Feature/Auth/EmailVerificationTest.php`, with `Mail::fake()`. It checks that:
  - register sends one email with a 6-digit code, and the table holds only its hash
  - the right code returns `204`, verifies the account and deletes the row; the same code then returns `invalid_code`
  - the email's capitals don't matter, and a code that starts with 0 works
  - a wrong code returns `invalid_code`; the 5th wrong attempt returns `expired_code`, and so does the right code after it
  - a code works just before 10 minutes and returns `expired_code` after
  - a new code replaces the old one
  - resend answers `204` for an unknown and for a verified email, and sends nothing
  - a second code within a minute, and the 6th within an hour, return `429` on resend. Codes sent by register and log-in count
  - the 11th request in a minute from one IP address returns `429`, on both endpoints
  - when sending fails: register still returns `201`, resend returns `503`, the next try isn't limited, and the code isn't in the log
  - a missing or malformed field returns `422` with an Arabic message
3.6 [x] Update `backend/tests/Feature/Auth/LoginTest.php`: replace the test that lets an unverified account log in. It now checks that the right password returns `403` `email_unverified`, creates no token and sends a code; that it sends none within a minute of the last one; and that a wrong password still returns `401` and sends nothing.
3.7 [x] Add the endpoints and the new errors to `backend/openapi.yaml`.
3.8 [x] Run `docker compose run --rm backend php artisan test` and `docker compose run --rm backend ./vendor/bin/pint --test`. Both must pass.

## 4. Shared database

Owner: Tasneem

4.1 [x] Tell Montaha that a migration is coming, and that from this phase on, unverified accounts can't log in on a backend that runs this branch. Then run `docker compose run --rm backend php artisan migrate:status`. Only `create_verification_codes_table` may be pending, and no unknown migration may be listed.
4.2 [x] Run `docker compose run --rm backend php artisan migrate`.

## 5. App: API and log-in state

Owner: Tasneem

5.1 [x] Add `verifyEmail` and `resendCode` to `lib/api/auth_api.dart`.
5.2 [x] In `lib/auth/session_controller.dart`:
  - `signUp` only registers. The sign-up screen then opens the code screen
  - add `verifyEmail`: checks the code, then calls `logIn`. It tells the screen when only the log-in failed, in place of `LogInAfterSignUpFailed`
  - add `resendCode`
5.3 [x] Update `test/support/fake_api.dart`, `test/api/auth_api_test.dart` and `test/auth/session_controller_test.dart`: the path and body of each call, a wrong code that sends no log-in, and a right code followed by a failed log-in.

## 6. App: code screen

Owner: Tasneem

6.1 [x] Add the texts to `lib/l10n/app_ar.arb`, in neutral wording, remove the ones no longer used, and run `fvm flutter pub get`. Add the design's missing colors to `lib/theme/app_theme.dart`.
6.2 [x] Add the shared widget `lib/widgets/code_field.dart` (Decision 13), with an Arabic label for screen readers, and its widget tests: typing, deleting, pasting, Arabic digits, and nothing but digits.
6.3 [x] Add `lib/screens/verify_email_screen.dart`, using `FormSubmission`:
  - fewer than 6 digits shows a message and sends nothing
  - an API error shows in the red box, and a refused code empties the field
  - "إعادة الإرسال" is off while the countdown runs. The countdown starts at 01:00 when the screen opens and after each new code, but not after a failed one
  - the password is passed to the screen in memory only
6.4 [x] `lib/screens/sign_up_screen.dart`: open the code screen after signing up. `lib/screens/login_screen.dart`: open it on `email_unverified`, instead of showing the message. In both cases the back arrow leads to log-in, with the email filled in.
6.5 [x] Add `test/screens/verify_email_screen_test.dart`, and update the tests of the other two screens. They check that:
  - sign-up opens the code screen, and the right code opens the logged-in screen with no second password
  - an `email_unverified` log-in opens the code screen; other log-in errors stay in the red box
  - wrong code, expired code, `429`, `503` and no connection show in the box
  - resend is off for 60 seconds, then sends one request, shows the green box and starts the countdown again
  - when only the log-in fails, log-in opens with the email filled in and the message from Decision 4
  - back leads to log-in
  - the screen doesn't overflow at 320×568, or at 390×844 with text at 200%
6.6 [x] Run `fvm dart format lib test`, `fvm flutter analyze` and `fvm flutter test`. All must pass.

## 7. Docs and wrap-up

Owner: Tasneem (7.1–7.3), Montaha (7.4)

7.1 [x] Update the root `README.md`: Mailpit and its address in *Daily commands*; the `MAIL_*` and `CACHE_STORE` values to copy into an existing `backend/.env`, under *After pulling changes*; the new endpoints, and where to find the code, in *API log-in*.
7.2 [x] Check that no `.env` file, token, code or real email address is tracked by git.
7.3 [x] Go through [validation.md](validation.md) on macOS with the iOS simulator and tick its items.
7.4 [x] On Windows, copy the new `MAIL_*` and `CACHE_STORE` values into `backend/.env`, then check the **(both)** items with the Android emulator.
