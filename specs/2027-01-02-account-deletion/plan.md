# Plan: Phase 1.5 Account deletion

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

Group 1 (backend) and groups 2 and 3 (app) touch different files. Group 2 needs only the endpoint as described in requirements.md. Group 3 needs group 2. There is no migration and no new package. Run the `docker compose` commands from the repo root, and the `fvm` commands from `mobile/`.

## 1. Endpoint

Owner: Tasneem

1.1 [x] Add `backend/app/Services/AccountDeletion.php`: in one transaction, delete the account's tokens, then the account. Its comment states the rule for later tables (Decision 4) and that 1.8 uses this service.
1.2 [x] Add `POST /account/delete` inside the `auth:sanctum` group, with its form request (`password` required, a string) and `backend/app/Http/Controllers/Auth/DeleteAccountController.php`. The controller counts wrong passwords for each account (5 per minute) and answers a wrong one with a validation error on `password`, using the existing text `auth.password`.
1.3 [x] Add `backend/tests/Feature/Auth/DeleteAccountTest.php`. It checks that:
  - the right password returns `204`, and the account, all its tokens and its codes are gone
  - another account, with its tokens and codes, isn't touched
  - a token of the deleted account returns `401` `unauthenticated`, from this phone and from another one
  - log-in with the deleted account returns `401` `invalid_credentials`, and `/password/forgot` returns `404` `account_not_found`
  - the same email can sign up again, as a new account with another ID
  - a wrong password returns `422` with "كلمة المرور غير صحيحة." on `password`, and deletes nothing
  - a missing password, or one that isn't a string, returns `422` and doesn't count as a wrong one
  - after 5 wrong passwords, the right one returns `429` and deletes nothing; after a minute it works
  - wrong passwords of one account don't block another account
  - no token, or a wrong one, returns `401`
  - when deleting the account fails, its tokens are still there
1.4 [x] Add the endpoint to `backend/openapi.yaml`, with every error in requirements.md.
1.5 [x] Run `docker compose run --rm backend php artisan test` and `docker compose run --rm backend ./vendor/bin/pint --test`. Both must pass.

## 2. App: API, session and shared parts

Owner: Tasneem

2.1 [x] Add `deleteAccount` to `lib/api/auth_api.dart`, with a test of its path, body and token in `test/api/auth_api_test.dart`. Update `test/support/fake_api.dart`.
2.2 [x] Add `deleteAccount` to `lib/auth/session_controller.dart`. It ends the session on the phone only after the API confirms. Its tests in `test/auth/session_controller_test.dart` check that:
  - success deletes the saved log-in, keeps the `device_id` and logs out
  - a wrong password, a `429` or a missing connection keeps the parent logged in
  - `unauthenticated` logs out
2.3 [x] Move the white card, the round icon, the title and the text of the success dialog in `lib/screens/new_password_screen.dart` into `lib/widgets/app_dialog.dart`. The dialog looks and behaves as before, and its tests pass without changes.
2.4 [x] Let `PrimaryButton` be coral for a permanent deletion. Add the missing design colors to `lib/theme/app_theme.dart` (`on-error` is `#2C3651`), and the snackbar's look to the theme.
2.5 [x] Add the texts to `lib/l10n/app_ar.arb`, and run `fvm flutter pub get`.

## 3. App: button, dialog and message

Owner: Tasneem

3.1 [x] Add `lib/screens/delete_account_dialog.dart`, using `FormSubmission` and `PasswordField`. After the deletion, `AuthGate` closes the dialog and shows log-in, so the dialog doesn't close itself. It gets the `ScaffoldMessenger` before the request, because it is gone by the time the snackbar shows.
3.2 [x] Add the "حذف الحساب" text button under log-out in `lib/screens/logged_in_screen.dart`. It opens the dialog. Correct the comment at the top of that file: 1.9 replaces the screen, not 2.5.
3.3 [x] Add `test/screens/delete_account_test.dart`. It checks that:
  - the button opens the dialog with the title, the text, the field and the two buttons
  - "إلغاء" and the back gesture close it and send nothing; a tap outside does nothing
  - an empty password shows "كلمة المرور مطلوبة" under the field and sends nothing
  - a wrong password shows the API's message under the field; typing removes it
  - a `429` and a missing connection show in the red box, the dialog stays open, and the parent is still logged in
  - while the request runs, a second tap sends nothing, and neither "إلغاء" nor the back gesture closes the dialog
  - success opens log-in with empty fields and the snackbar "تم حذف الحساب نهائياً"
  - `unauthenticated` opens log-in without the snackbar
  - a normal log-out shows no snackbar
3.4 [x] Add the logged-in screen and the dialog, also with errors, to `test/screens/small_screens_test.dart`: no overflow at 320×568, or at 390×844 with text at 200%.
3.5 [x] Run `fvm dart format lib test`, `fvm flutter analyze` and `fvm flutter test`. All must pass.

## 4. Docs and wrap-up

Owner: Tasneem (4.1–4.3), Montaha (4.4)

4.1 [ ] Update the root `README.md`: the endpoint and the rule for later tables (Decision 4) in *API log-in*; `app_dialog.dart` and the coral button in *App screens*.
4.2 [ ] Check that no `.env` file, token, code, password or real email address is tracked by git.
4.3 [ ] Go through [validation.md](validation.md) on macOS with the iOS simulator and tick its items.
4.4 [ ] On Windows with the Android emulator, check the **(both)** items.
