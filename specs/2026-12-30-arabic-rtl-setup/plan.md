# Plan: Phase 0.5 Arabic & RTL setup

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

Groups 1 and 2 don't depend on each other and touch different files. Group 3 comes last.

## 1. Arabic and RTL in the app (Flutter)

Owner: Montaha

1.1 [x] Add the packages: `cd mobile && fvm flutter pub add flutter_localizations --sdk=flutter`, then `fvm flutter pub add intl:any` (`flutter_localizations` decides the `intl` version). Commit `pubspec.yaml` and `pubspec.lock` together.
1.2 [x] Set up the generated translations:
  - `generate: true` under `flutter:` in `pubspec.yaml`
  - `mobile/l10n.yaml` with `arb-dir: lib/l10n`, `template-arb-file: app_ar.arb`, `output-localization-file: app_localizations.dart` and `nullable-getter: false`
  - `mobile/lib/l10n/app_ar.arb` with the texts in requirements.md
  - `lib/l10n/app_localizations*.dart` in `mobile/.gitignore`
1.3 [x] In `mobile/lib/main.dart`, give `MaterialApp` `locale: Locale('ar')` and the generated `localizationsDelegates` and `supportedLocales`, and read the title with `onGenerateTitle`. In `MyApp.build`, before `MaterialApp`, call `DateFormat.useNativeDigitsByDefaultFor('ar', false)`, so the widget tests cover it too.
1.4 [x] Replace the English texts in `mobile/lib/screens/health_screen.dart` with the generated ones.
1.5 [x] Update `mobile/test/widget_test.dart` to the Arabic texts. All existing cases stay.
1.6 [x] Add `mobile/test/localization_test.dart`, which starts `MyApp` and checks that:
  - the text direction is RTL and the locale is `ar`
  - both stay the same when the phone's language is English (`tester.platformDispatcher.localesTestValue`)
  - `DateFormat.yMMMMd('ar')` gives `30 ديسمبر 2026` for 2026-12-30, and `MaterialLocalizations.formatFullDate` has no Arabic-Indic digits
1.7 [x] Add `CFBundleLocalizations` with `ar` to `mobile/ios/Runner/Info.plist`.
1.8 [x] Run `cd mobile && fvm flutter test`, `fvm flutter analyze` and `fvm dart format --output=none --set-exit-if-changed lib test`. All must pass.
1.9 [x] Raise the health check timeout from 5 to 15 seconds in `mobile/lib/api/health_api.dart` and its test (Decision 11). Added during validation, when the 5 seconds ran out on a working server.

## 2. Arabic and RTL in Laravel

Owner: Montaha

2.1 [x] In `backend/config/app.php`, set `'locale' => 'ar'` and `'fallback_locale' => 'en'`, without `env()`. Remove `APP_LOCALE` and `APP_FALLBACK_LOCALE` from `backend/.env.example`.
2.2 [x] Add `auth.php`, `pagination.php`, `passwords.php` and `validation.php` in `backend/lang/ar/`: the Arabic translation of the files in `vendor/laravel/framework/src/Illuminate/Translation/lang/en/`, with the same keys and placeholders (`:attribute`, `:min`…).
2.3 [x] Add `backend/lang/ar/dashboard.php` with the texts of the temporary page.
2.4 [x] Add the base layout `backend/resources/views/layouts/admin.blade.php`: `lang="ar"`, `dir="rtl"`, UTF-8, the viewport tag, a title and a content section. No `@vite` (Decision 9).
2.5 [x] Add the temporary page `backend/resources/views/home.blade.php` on that layout, point `/` to it in `backend/routes/web.php`, and delete `welcome.blade.php`.
2.6 [x] Add `backend/tests/Feature/LocalizationTest.php`. It checks that:
  - `/` returns 200 with `lang="ar"`, `dir="rtl"` and the Arabic heading
  - with the date set to 2026-12-30, `/` shows `30 ديسمبر 2026`
  - a failed `required` rule gives an Arabic message
  - every key in Laravel's four English files exists in `lang/ar`, with the same placeholders
2.7 [x] Run `docker compose run --rm backend php artisan test` and `docker compose run --rm backend ./vendor/bin/pint --test`. Both must pass.

## 3. Docs and wrap-up

Owner: Montaha (3.1–3.3), Tasneem (3.4)

3.1 [x] Update the root `README.md` with a short *Arabic and RTL* section: where the texts live in each project, that no text is written directly in a screen or a Blade view, start and end instead of left and right (Decision 10), and Western digits (Decision 4).
3.2 [x] Check that no `.env` file or credentials are tracked by git.
3.3 [x] Go through [validation.md](validation.md) and tick the Windows and Android items.
3.4 [x] On macOS, check the macOS and iOS items in [validation.md](validation.md). Done by Tasneem, as reported by Montaha on 2026-12-30.
