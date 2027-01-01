# Validation: Phase 1.2 Parent auth screens (mobile)

The phase can be merged when every item below is true on a fresh clone of the `feature/1.2-parent-auth-screens` branch. Items marked **(both)** are checked on the Android emulator (Windows) and the iOS simulator (macOS). The others are checked once.

**Checked 2026-12-31:** the **(both)** items passed on the Android emulator (Windows) and on the iOS simulator (macOS).

## Tests and lint

Run from `mobile/`, after `fvm flutter pub get`.

- [x] **(both)** `fvm flutter test` passes, including the tests listed in plan.md, 2.6, 3.2 and 4.8. *macOS: passed 2026-12-31.*
- [x] `docker compose run --rm backend php artisan test` and `docker compose run --rm backend ./vendor/bin/pint --test` pass, from the repo root.
- [x] `fvm flutter analyze` reports no issues.
- [x] `fvm dart format --output=none --set-exit-if-changed lib test` exits without changes.
- [x] The pull request's three checks, `backend`, `mobile` and `recommender`, pass. *Passed 2026-12-31 (#20).*

## Setup for the manual checks

Start the backend with `docker compose up backend`, then run `fvm flutter run` from `mobile/`. The database is shared, so use a made-up address that has no account yet, such as `montaha-test-12@example.com`, and a test password that you use nowhere else. Open http://localhost:8000/api/v1/health just before testing, because the first request after a pause is slow (Decision 15).

## Sign-up

- [x] **(both)** With no saved log-in, the app opens the log-in screen. The splash shows only while the app reads the saved log-in, so it may be too short to see: it has no minimum display time. "إنشاء حساب" opens sign-up. *macOS: passed 2026-12-31. The splash was too short to see on the iOS simulator.*
- [x] **(both)** "8 أحرف على الأقل" is visible under the password before typing anything. *macOS: passed 2026-12-31.*
- [x] Sending an empty form shows a message under each of the three fields, and the backend's terminal shows no request.
- [x] `mona@mail` shows "البريد الإلكتروني غير صحيح", and a 7-character password is refused under its field.
- [x] **(both)** A valid sign-up opens the logged-in screen with the parent's name and email, without asking for the password again. *macOS: passed 2026-12-31. For the password, iOS first opens its own "Use Strong Password?" sheet; closing it to type a password works, and accepting it fills the field.*
- [x] Signing up with the same email again shows the API's Arabic message under the email.

## Log-in and log-out

- [x] **(both)** After closing the app completely and opening it again, the parent is still logged in. *macOS: passed 2026-12-31.*
- [x] **(both)** "تسجيل الخروج" returns to log-in, and it is still log-in after reopening the app. *macOS: passed 2026-12-31.*
- [x] After log-out, the backend's terminal shows a `/api/v1/logout` request.
- [x] **(both)** Logging in with the account just created works. *macOS: passed 2026-12-31.*
- [x] **(both)** A wrong password shows "البريد أو كلمة المرور غير صحيحة" in the red box, and the email stays filled in. *macOS: passed 2026-12-31.*
- [x] After 5 wrong passwords in a minute, the next attempt shows "محاولات كثيرة. يمكن المحاولة مرة أخرى بعد … ثانية." with the seconds left.
- [x] **(both)** While logged in, delete the app from the emulator or simulator, then run `fvm flutter run` again: the app opens log-in, and logging in works. On iOS this proves that the token left in the Keychain is cleared. *macOS: passed 2026-12-31.*

## Without a server

- [x] With the backend stopped (`docker compose stop backend`), log-in shows "تعذّر الاتصال بالخادم. يرجى التحقق من الإنترنت والمحاولة مرة أخرى." within about 30 seconds (`fvm flutter run` is a debug build), and the button works again.
- [x] **(both)** While logged in, with the backend stopped, "تسجيل الخروج" returns to log-in at once. With the backend started again, logging in works. *macOS: passed 2026-12-31.*

## Look

- [x] **(both)** Splash, log-in, sign-up and the red error box match their Stitch screens in requirements.md in colors, font, spacing and layout, except for the differences in Decision 12. *macOS: passed 2026-12-31. The splash was checked by opening it on its own, because it is not visible at launch.*
- [x] **(both)** Everything is in Arabic and right to left, also with the phone set to English. The email is typed left to right. *macOS: passed 2026-12-31.*
- [x] **(both)** With the keyboard open, the focused field is visible and the form scrolls to the button. *macOS: passed 2026-12-31.*
- [x] There is no "نسيت كلمة المرور؟" link, and no health-check screen.
- [x] Every text in `mobile/lib/l10n/app_ar.arb` is neutral, with no command or ending that is only feminine or only masculine. The splash shows "متابعة صحة طفلك" and the name hint "الاسم الكامل".
- [x] No text is written directly in a screen or widget: `LC_ALL=C.UTF-8 grep -rnP '[\x{0600}-\x{06FF}]' mobile/lib --include='*.dart' --exclude='app_localizations*'` (Git Bash) finds nothing outside comments.

## Secrets and privacy

- [x] The token and `device_id` are written only by `session_store.dart`, through `flutter_secure_storage`. `shared_preferences` holds only the first-launch flag, and the password is never saved.
- [x] The `fvm flutter run` output shows no password and no token during sign-up, log-in and log-out.
- [x] `android:allowBackup="false"` is set in `AndroidManifest.xml`.
- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.
- [x] No token or real email address appears in the changes: read `git diff main...HEAD`.

## Docs

- [x] The README no longer says that the first screen checks the API, and has the changes in plan.md, 6.1.
- [x] The font's license, `OFL.txt`, is in `mobile/assets/fonts/`.
- [x] After the first iOS build, `git status` on macOS shows no uncommitted change under `mobile/ios/`. *Passed 2026-12-31.*
