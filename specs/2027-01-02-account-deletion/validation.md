# Validation: Phase 1.5 Account deletion

The phase can be merged when every item below is true on a fresh clone of the `feature/1.5-account-deletion` branch. Items marked **(both)** are checked on the iOS simulator (macOS) and the Android emulator (Windows). The others are checked once.

## Tests and lint

Run the backend commands from the repo root, and the `fvm` commands from `mobile/`.

- [x] **(both)** `docker compose run --rm backend php artisan test` passes, including the tests listed in plan.md, 1.3. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** `fvm flutter test` passes, including the tests listed in plan.md, 2.1, 2.2, 3.3 and 3.4. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] `docker compose run --rm backend ./vendor/bin/pint --test` passes. *Passed 2027-01-02.*
- [x] `fvm flutter analyze` reports no issues, and `fvm dart format --output=none --set-exit-if-changed lib test` exits without changes. *Passed 2027-01-02.*
- [x] The pull request's three checks, `backend`, `mobile` and `recommender`, pass. *Passed 2027-01-02 (#24).*
- [x] The phase adds no migration: `git diff --stat main...HEAD -- backend/database/migrations` prints nothing. *Passed 2027-01-02.*

## Setup for the manual checks

Start the backend with `docker compose up backend`, open Mailpit at http://localhost:8025, then run `fvm flutter run` from `mobile/`. **The database is shared and a deletion can't be undone**, so delete only accounts that you created for this check, with your own made-up address, such as `tasneem-test-15@example.com`. Sign up, verify the account and log in first.

## Main flows

- [x] **(both)** "حذف الحساب" is under "تسجيل الخروج" on the logged-in screen. It opens the dialog "حذف الحساب نهائياً", which says that the account and the children's files can't be restored. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** "إلغاء" closes the dialog, and so does the phone's back gesture. A tap outside doesn't. The parent is still logged in. *macOS: passed 2027-01-02, except the back gesture: iOS has none that closes a dialog, so it is checked on Android only. Windows: passed 2027-01-02, including the back gesture.*
- [x] **(both)** "حذف نهائياً" with an empty field shows "كلمة المرور مطلوبة" under it. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** A wrong password shows "كلمة المرور غير صحيحة." under the field. The dialog stays open. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** The right password opens log-in directly. Its fields are empty, and a snackbar at the bottom says "تم حذف الحساب نهائياً", then closes by itself. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** Logging in with the deleted account shows "البريد أو كلمة المرور غير صحيحة". *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** After closing and reopening the app, log-in shows, without the snackbar. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** Signing up again with the same email works. The new account gets a code and can log in. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] With the backend stopped, "حذف نهائياً" shows the no-connection message in the red box. The dialog stays open, and the parent is still logged in after restarting the app. With the backend started again, the deletion works. *Passed 2027-01-02.*
- [x] After 5 wrong passwords, the next try shows the message with the seconds to wait in the red box, even with the right password. After the wait, the right password works. *Passed 2027-01-02.*
- [x] "تسجيل الخروج" still works and shows no snackbar. *Passed 2027-01-02.*

## API details

Checked with `curl`.

- [x] Get two tokens with two different `device_id` values. `POST /account/delete` with the first one and the right password returns `204` with no body. `POST /logout` then returns `401` with `unauthenticated` for both tokens. *Passed 2027-01-02.*
- [x] `/account/delete` with a wrong password returns `422`, with the Arabic message in `errors.password`. *Passed 2027-01-02.*
- [x] `/account/delete` without a token returns `401` with `unauthenticated`. *Passed 2027-01-02.*
- [x] `/password/forgot` for the deleted email returns `404` with `account_not_found`, and no email arrives. *Passed 2027-01-02.*

## Data is really gone

- [x] Before deleting, note the account's ID from the log-in answer, and ask for a password reset code so that the account has a row in `verification_codes`. After deleting, this command, with that ID in place of `ID`, prints `0 0 0` (*passed 2027-01-02*):

  ```sh
  docker compose run --rm backend php artisan tinker --execute='echo DB::table("users")->where("id", ID)->count(), " ", DB::table("personal_access_tokens")->where("tokenable_id", ID)->count(), " ", DB::table("verification_codes")->where("user_id", ID)->count();'
  ```

- [x] The other developer's test account still logs in. *Passed 2027-01-02 with two new test accounts instead, because the password of an older one wasn't at hand: after deleting the first through the API, the second kept its session and logged in again, and no other account in the shared database was removed.*

## Look

- [x] **(both)** The dialog matches the Stitch screen "حذف الحساب نهائياً — Delete Account" in colors, font, spacing and layout, except for the differences in Decision 12. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] **(both)** With the keyboard open, the field and both buttons of the dialog can be reached by scrolling. *macOS: passed 2027-01-02. Windows: passed 2027-01-02.*
- [x] The success dialog of the password reset looks the same as before. *Passed 2027-01-02: its rendered image is identical to the one on `main`.*
- [x] Every new text in `mobile/lib/l10n/app_ar.arb` is neutral, with no command or ending that is only feminine or only masculine. *Passed 2027-01-02.*

## Secrets and privacy

- [x] No password and no token appears in `backend/storage/logs/laravel.log`, in the backend's terminal or in the `fvm flutter run` output. *Passed 2027-01-02.*
- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing. *Passed 2027-01-02.*
- [x] No token, code, password or real email address appears in the changes: read `git diff main...HEAD`. *Passed 2027-01-02.*

## Docs

- [x] `backend/openapi.yaml` describes the endpoint and every error in requirements.md. *Passed 2027-01-02.*
- [x] The README has the changes in plan.md, 4.1, including the rule for later tables. *Passed 2027-01-02.*
