# Plan: Phase 1.2 Parent auth screens (mobile)

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

The groups are done in order, except that 1 and 2 don't depend on each other. Run the `fvm` commands from `mobile/`, and the `docker compose` commands from the repo root.

## 1. Theme and shared widgets

Owner: Montaha

1.1 [x] Add the packages: `fvm flutter pub add flutter_riverpod flutter_secure_storage shared_preferences uuid flutter_svg`. Commit `pubspec.yaml` and `pubspec.lock` together.
1.2 [x] Add Tajawal (400, 500, 700, 800) and its `OFL.txt` license from the Google Fonts repository under `assets/fonts/`, and the logo from the Stitch HTML as `assets/images/logo.svg`. Declare both in `pubspec.yaml`.
1.3 [x] Add `lib/theme/app_theme.dart` with the colors, text styles, spacing and corner radius from the Stitch designs, and use it in `MyApp`. Screens take colors from the theme, never as hex values.
1.4 [x] Add the shared widgets in `lib/widgets/`, with widget tests:
  - `AppTextField`: label, start icon, help text and error state
  - `PasswordField`: the same, with a show/hide button that has an Arabic label for screen readers
  - `PrimaryButton`: while a request runs, it shows progress and ignores taps
  - `ErrorBox`: the red box from the Login Error design
  - `AuthLayout`: logo, title, white card and bottom link. It scrolls when the keyboard is open

  Email text is typed left to right but sits on the right, as in the design. Everything else uses start and end.

## 2. API client and saved session

Owner: Montaha

2.1 [x] Add `lib/auth/session_store.dart`: reads, saves and clears the token and the parent's `id`, `name` and `email`, and returns the `device_id`, creating it the first time. Clearing keeps the `device_id`. Storage that can't be read is cleared and counts as logged out. Use `first_unlock_this_device` on iOS. On the first launch after an install (no flag in `shared_preferences`), it clears the saved session before reading it, then saves the flag (Decision 6).
2.2 [x] Set `android:allowBackup="false"` in `android/app/src/main/AndroidManifest.xml`.
2.3 [x] Add `lib/api/api_client.dart`: one Dio with the base URL, `Accept: application/json` and the timeouts in Decision 15 (15 seconds, or 30 in debug builds). An interceptor adds the token, and reports a `401` `unauthenticated` together with the token that was used. Don't add a request logger: it would print passwords and tokens.
2.4 [x] Add `lib/api/api_error.dart`: turns a failed request into field errors, a message from the API, "no connection" or "unknown", as in the table in requirements.md.
2.5 [x] Add `lib/api/auth_api.dart` with `register`, `login` and `logout`.
2.6 [x] Add tests in `test/api/` and `test/auth/`, with `FakeAdapter`. They check that:
  - each call sends the right path and body, and the token goes only on requests made while logged in
  - each row of the error table gives the right result, including a body that isn't JSON
  - the `device_id` is a valid UUID, stays the same on the next read, and survives clearing
  - unreadable storage gives a logged-out app
  - with a saved token and no first-launch flag, the token is deleted, the app is logged out and the `device_id` stays. With the flag, the token is kept
  - if that deletion fails, the app is logged out and the flag isn't saved, so the next launch tries again
  - the client times out after 15 seconds in release builds and 30 in debug builds
2.7 [x] Make the "too many attempts" message neutral (Decision 14): change `throttle` in `backend/lang/ar/auth.php`, the expected text in `backend/tests/Feature/Auth/LoginTest.php` and `RegisterTest.php`, and the example in `backend/openapi.yaml`. Then run `docker compose run --rm backend php artisan test` and `docker compose run --rm backend ./vendor/bin/pint --test`.

## 3. Log-in state

Owner: Montaha

3.1 [x] Add `lib/auth/session_controller.dart`, a Riverpod notifier with three states: loading, logged out and logged in (with the parent). It has:
  - `logIn`: calls the API, saves the session, then changes the state
  - `signUp`: registers, then calls `logIn`. It tells the screen when only the second step failed (Decision 2)
  - `logOut`: clears the phone and changes the state first, then calls the API with the old token and ignores a failure (Decision 5)
  - the reaction to a refused token, only if it is still the current one (Decision 7)
3.2 [x] Add tests in `test/auth/session_controller_test.dart` for each of these, including log-out with no connection and a late `401` for an older token.

## 4. Screens

Owner: Montaha

4.1 [x] Add the texts to `lib/l10n/app_ar.arb`, in neutral wording (Decision 14), then run `fvm flutter pub get`.
4.2 [x] Add `lib/screens/splash_screen.dart`, and an `AuthGate` in `lib/main.dart` that shows the splash, log-in or the logged-in screen from the state. When the state changes, close any screen opened on top. Wrap the app in `ProviderScope`.
4.3 [x] Add `lib/screens/login_screen.dart`.
4.4 [x] Add `lib/screens/sign_up_screen.dart`.
4.5 [x] Add `lib/screens/logged_in_screen.dart`, with a comment saying that 2.5 replaces it.
4.6 [x] Set autofill hints on the email and password fields, so the phone's password manager can fill and save them.
4.7 [x] Remove `lib/screens/health_screen.dart`, `lib/api/health_api.dart`, `test/api/health_api_test.dart`, `test/widget_test.dart` and the health texts. Point `test/localization_test.dart` at the log-in screen.
4.8 [x] Add widget tests in `test/screens/`. They check that:
  - the app opens log-in with no saved token, and the logged-in screen with one
  - the 8-character minimum is visible before typing anything
  - invalid fields show their messages and send nothing: an empty name, `mona@mail`, a 7-character password, 37 Arabic letters
  - 8 characters, 72 English letters and 36 Arabic letters are accepted
  - `422` shows under the field; `401`, `429`, no connection and `500` show in the box
  - a second tap while a request runs sends nothing
  - sign-up logs in by itself, and opens log-in with the email filled in when that log-in fails
  - log-out returns to log-in, also with no connection
  - the show/hide button works
  - no screen overflows at 320×568, or at 390×844 with text at 200%
4.9 [x] Run `fvm dart format lib test`, `fvm flutter analyze` and `fvm flutter test`. All must pass.

## 5. iOS project

Owner: Tasneem

5.1 [x] On macOS, run `fvm flutter pub get` and `fvm flutter run` on the iOS simulator. `flutter_secure_storage` and `shared_preferences` are the app's first native plugins, so the first build may change files under `mobile/ios/`. Windows can't generate these: commit them to this branch. Done 2026-12-31: the build changed no tracked file, so there was nothing to commit.

## 6. Docs and wrap-up

Owner: Montaha (6.1–6.3), Tasneem (6.4)

6.1 [x] Update the root `README.md`:
  - *Pointing the app at the API* says that the first screen shows whether the API was reached. Replace this with the `curl` health check
  - in *API log-in*, add where the app keeps the token and `device_id`
  - add where the theme and shared widgets are, for new screens
6.2 [x] Check that no `.env` file, token or real email address is tracked by git.
6.3 [x] Go through [validation.md](validation.md) on Windows with the Android emulator and tick its items.
6.4 [x] Check the **(both)** items on macOS with the iOS simulator. Done 2026-12-31; one remark, on the splash, is in validation.md.
