# Requirements: Phase 0.5 Arabic & RTL setup

## Context

Fifth and last phase of **Stage 0: Foundation** in [roadmap.md](../roadmap.md).

> **Outcome:** Flutter app and Laravel admin dashboard set to Arabic with RTL from the start.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Flutter (`mobile/`) | Runs in Arabic and RTL, with its texts in a translation file (Flutter `intl`) |
| Laravel (`backend/`) | Uses the Arabic locale for its messages, and gets the base RTL layout for the dashboard |

Every screen from Stage 1 on is built on this setup, so no later phase has to add Arabic or fix the direction afterwards.

Mission principle: **Simplicity for tired parents.** The language is plain, and the app is in Arabic whatever the phone's language is.

Branch: `feature/0.5-arabic-rtl-setup`

## Scope

### In scope

**Flutter**

- Arabic is the only locale. The app is in Arabic and RTL even on a phone set to another language.
- App texts live in `mobile/lib/l10n/app_ar.arb`. Flutter generates the Dart class that reads them.
- Dates and numbers are shown with Western digits (`30 ديسمبر 2026`).
- iOS knows that the app is in Arabic (`CFBundleLocalizations`).
- The temporary health screen from phase 0.3 in Arabic. Its behavior doesn't change, except for a longer timeout (Decision 11):

  | Place | Text |
  |---|---|
  | App title | متابعة صحة الطفل |
  | Screen title | فحص الخادم |
  | Checking | جارٍ فحص الخادم… |
  | Connected | تم الاتصال بالخادم |
  | Connected, second line | قاعدة البيانات تعمل |
  | Database unavailable | الخادم يعمل، لكن قاعدة البيانات غير متاحة |
  | Server unreachable | تعذّر الاتصال بالخادم |
  | Retry button | إعادة المحاولة |

**Laravel**

- The locale is `ar`, for the dashboard and for the API's messages.
- Laravel's own messages (validation, log-in, passwords, pagination) in Arabic.
- A base Blade layout for the dashboard, with `lang="ar"` and `dir="rtl"`.
- A temporary Arabic page at `/`, built on that layout, replacing Laravel's English welcome page:

  | Place | Text |
  |---|---|
  | Browser title and heading | لوحة التحكم — متابعة صحة الطفل |
  | Sentence | لوحة التحكم قيد الإنشاء. |
  | Date line | تاريخ اليوم: 30 ديسمبر 2026 (today's date) |

**Both**

- The README has the rules for writing Arabic texts and RTL layouts.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Arabic font and design colors in the app | 1.2 |
| Arabic font, design colors and Tailwind/Vite assets in the dashboard, and building them in CI | 1.6 |
| Dashboard log-in and shell (navigation, home page), and Arabic error pages (404, 500) | 1.6 |
| Showing times in the parent's time zone | 3.8, with the first reminders |
| Full review of the Arabic texts and the RTL direction | 7.3 |
| The app's name and icon on the phone's home screen | Not in the roadmap yet |
| A second language, or a language switcher | Not planned |

## UI designs

Stitch project: Remix of Arabic Baby Care Onboarding App Edited (`14292862199377992446`)

None. Both screens are temporary and have no design, and the font and colors come later (Decision 2).

## Decisions

1. **Owner:** the phase is small, and the Flutter and Laravel parts follow the same rules. Decision: **Montaha implements the whole phase and checks it on Windows and the Android emulator. Tasneem checks it on macOS and the iOS simulator.**
2. **Font and colors:** they come from Stitch, and the Stitch connection wasn't available when this spec was written. Decision: **set the language and direction only, with system fonts.** The font and colors come with the first designed screens, in 1.2 (app) and 1.6 (dashboard), where they can be compared with the design. Both platforms already show Arabic with their system fonts.
3. **One language:** the app and the dashboard serve Arabic speakers, and no spec asks for another language. Decision: **Arabic only, with no switcher, and the locale fixed to `ar` in the app.** Following the phone's language would add nothing with one locale. Texts still go in translation files, so they can be reviewed in one place (7.3).
4. **Digits:** in Arabic, Flutter's `intl` writes numbers with Western digits (`1,234.5`) but dates with Arabic-Indic ones (`٣٠ ديسمبر ٢٠٢٦`), so the two would be mixed. Seen on 2026-12-30 with Flutter 3.47.9. Decision: **Western digits (0123) everywhere, in the app and the dashboard.** They match what parents type into forms, and need no conversion before going to the API.
   - Flutter: `DateFormat.useNativeDigitsByDefaultFor('ar', false)`. It also covers Flutter's own widgets, such as the date picker's texts.
   - Laravel: nothing to change. Carbon already writes Arabic dates with Western digits.
5. **Generated Dart files:** Flutter generates `app_localizations*.dart` from the ARB file on every `flutter pub get` and build. Decision: **don't commit them.** They can't go out of date or conflict in a merge, and CI gets them from its `flutter pub get` step, so `ci.yml` doesn't change.
6. **Laravel locale:** each developer's `backend/.env` already contains `APP_LOCALE=en`, copied from `.env.example`. A new default in `config/app.php` would lose to it, and the two machines could differ. Decision: **write `ar` directly in `config/app.php`, with `en` as the fallback, and remove both settings from `.env.example`.** The old lines in `.env` files then do nothing.
7. **Laravel's Arabic messages:** Laravel ships them in English only. Decision: **our own files in `backend/lang/ar/`, with no translation package.** It is four short files that rarely change, and we control the wording. A test checks that every English key has an Arabic one, so a Laravel upgrade that adds a message is noticed.
8. **Temporary page at `/`:** the dashboard has no pages until 1.6. Decision: **the base layout now, with a simple page on it, so RTL can be seen and tested.** The page needs no log-in and shows no data. 1.6 replaces the page and keeps the layout.
9. **No Tailwind yet:** `@vite` fails when the assets aren't built, and CI doesn't build them until 1.6 (phase 0.4). Decision: **the layout doesn't load assets in this phase; the page has a few lines of plain CSS.**
10. **Direction in code:** a fixed left or right breaks in RTL. Decision: **always use start and end.** In Flutter: `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start`. In Blade: Tailwind's `ms-`, `me-`, `ps-`, `pe-`, `text-start`, or CSS logical properties (`margin-inline-start`). Values that are the same on both sides, like `EdgeInsets.all`, are fine.
11. **Health check timeout:** on 2026-12-30 the health endpoint took 4 to 7 seconds on Windows, about 4 of them to connect to Supabase, so the app often reported a working server as unreachable. Decision: **15 seconds instead of 5.** This replaces Decision 8 of [phase 0.3](../2026-12-29-health-check/requirements.md). The cost: a server that never answers is reported after up to 15 seconds. The first request after a pause can still take longer (12 to 24 seconds measured, with the emulator running); tapping the retry button then works.
