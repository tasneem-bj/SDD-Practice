# Requirements: Phase 1.2 Parent auth screens (mobile)

## Context

Second phase of **Stage 1: Accounts & Admin Access** in [roadmap.md](../roadmap.md).

> **Outcome:** Sign up, log in, log out in Flutter through the Laravel API; API calls carry the Sanctum token. The sign-up screen shows the 8-character password minimum before the parent submits the form.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Flutter app | The screens, the saved token and `device_id`, and the log-in state |
| Laravel | The app uses `POST /register`, `/login` and `/logout` from [phase 1.1](../2026-12-31-parent-auth-api/requirements.md). Only the wording of one message changes (Decision 14) |

These are the app's first real screens. The theme, the form widgets and the API client made here are reused by every later screen.

Mission principles: **Simplicity for tired parents** (parents type their password once and stay logged in) and **Privacy of child data** (the token opens the parent's account, so it is kept in the phone's secure storage).

Branch: `feature/1.2-parent-auth-screens`

## Scope

### In scope

- Four screens:

  | Screen | What it does |
  |---|---|
  | Splash | Shows the logo while the app reads the saved token, then opens log-in or the logged-in screen |
  | Log-in | Email and password. Links to sign-up |
  | Sign-up | Name, email and password, with "8 أحرف على الأقل" always visible under the password. Links to log-in |
  | Logged in (temporary) | A greeting with the parent's name, the email and a "تسجيل الخروج" button |

- The parent stays logged in after closing the app, until log-out. A fresh install always starts logged out.
- Neutral wording in every text of these screens (Decision 14).
- One API client that adds `Authorization: Bearer <token>` to every request when the parent is logged in.
- A random `device_id` (UUID), created once and kept after log-out.
- How the app shows each error:

  | Situation | What the parent sees |
  |---|---|
  | A field is empty or invalid before sending | A message under the field. Nothing is sent |
  | `422` | The API's message under each field |
  | `401` `invalid_credentials`, and `429` `too_many_attempts` | The API's message in the red box at the top of the form |
  | Another error with a `code` and a `message` | The API's message in the same box, so the refusals added in 1.3 and 1.8 already show |
  | No connection, or no answer within 15 seconds (30 in debug builds, Decision 15) | "تعذّر الاتصال بالخادم. يرجى التحقق من الإنترنت والمحاولة مرة أخرى." in the same box |
  | Anything else, such as `500` | "حدث خطأ. يرجى المحاولة مرة أخرى." in the same box |

- The app's theme (colors, Tajawal font, spacing, corner radius) from the Stitch designs.
- Unit and widget tests.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Email code after sign-up, and refusing unverified accounts | 1.3 |
| Password reset, and its "نسيت كلمة المرور؟" link | 1.4 |
| Account deletion | 1.5 |
| The "حسابك موقوف حالياً" box with its own icon and text | 1.8 |
| Editing the parent's name, and refreshing it from the API | 1.9 |
| The real home screen and the bottom navigation | 2.5 |
| Registering the phone for notifications | 3.7 |
| The medical disclaimer. No screen in this phase shows health information | 7.2 |

## UI designs

Stitch project: Remix of Arabic Baby Care Onboarding App Edited (`14292862199377992446`)

| Screen (as named in Stitch) | Screen ID | Used for |
|---|---|---|
| شاشة البداية — Splash | `node_14405928442321005662` | Splash |
| إنشاء حساب — Sign Up | `node_3586479709293108088` | Sign-up, and the look of a field with an error |
| تسجيل الدخول — Login | `node_8306862521072226799` | Log-in |
| تسجيل الدخول (حالة الخطأ - نسخة ٢) — Login Error | `node_16459117785789840053` | The red error box, on log-in and sign-up |

Two related screens are not built here: `تسجيل الدخول (حالة الخطأ) — Login Error` (`node_12922782659449908568`) is the deactivated account, for 1.8, and `حسابي (الأطفال المحذوفون) — Account` (`node_1604541059395875416`) is mostly later phases. The temporary logged-in screen has no design.

## Decisions

1. **Owner:** the phase is almost all mobile, and Tasneem did 1.1. Decision: **Montaha implements it and checks it on Windows with the Android emulator. Tasneem checks it on macOS with the iOS simulator.**
2. **After sign-up:** register returns no token. Decision: **the app logs in by itself with the same email and password**, so the parent types them once. In 1.3 the code screen comes between the two steps.
   - If sign-up works but this log-in fails, the account already exists, and sending the form again would say that the email is taken. The app then opens log-in with the email filled in and the message "تم إنشاء حسابك. يمكنك الآن تسجيل الدخول."
3. **After log-in:** the home screen comes in 2.5, and most of the Account design needs later phases. Decision: **a temporary logged-in screen with a log-out button.** 2.5 replaces it. **Updated 2027-01-02:** 1.9 replaces it, with the "حسابي" screen. 2.5 adds the home screen and the bottom navigation.
4. **Health-check screen:** it was the temporary start screen from 0.3. Decision: **remove it with `HealthApi`, their tests and their texts.** The `GET /api/v1/health` endpoint stays.
5. **Log-out without internet:** a parent must always be able to log out of the phone. Decision: **the app deletes its token and shows log-in at once, then tells the server, and ignores a failure.** The cost: the old token can stay valid on the server until the next log-in from this phone, which deletes it. The app keeps no copy of it.
6. **What is saved, and where:** a token in ordinary app settings could be read from a backup or a rooted phone. Decision: **`flutter_secure_storage` (Keychain on iOS, Keystore on Android) holds the token, the parent's `id`, `name` and `email`, and the `device_id`.** The password is never saved. The name and email are saved because no endpoint returns them before 1.9.
   - **Backups:** two phones with the same `device_id` would log each other out. So Android backup is off (`allowBackup="false"`), and iOS items stay on the device (`first_unlock_this_device`).
   - **Unreadable storage:** the app clears it and shows log-in, instead of crashing or staying on the splash.
   - **Reinstalling on iOS:** the Keychain survives deleting the app, so a reinstall would open the old account, maybe for another person. On the first launch after an install, the app deletes any saved token and parent data before reading them, and starts logged out. It knows the first launch from a flag in `shared_preferences`, which is deleted with the app. The flag is saved only after the deletion works. The `device_id` stays, so the next log-in from this phone also ends the old token on the server.
7. **Token refused by the server:** a token can end from outside the app, for example when an account is deactivated (1.8). Decision: **when a request made with the current token gets `401` `unauthenticated`, the app deletes the token and shows log-in.** `invalid_credentials` doesn't trigger this, and neither does a late answer to an older token.
8. **Checking fields in the app:** the API checks everything, but waiting for it is slow. Decision: **the app checks first, and the API has the last word.**

   | Field | Sign-up | Log-in |
   |---|---|---|
   | Name | Not empty, up to 255 characters | – |
   | Email | Not empty, looks like `name@domain.tld` | Same |
   | Password | At least 8 characters, at most 72 bytes in UTF-8 | Not empty |

   The password rule is Decision 6 of phase 1.1. Log-in doesn't check the length, so it never explains the rule to someone guessing. Spaces around the name and email are removed; the password is sent exactly as typed.
9. **Navigation:** only two states matter now, logged in or not. Decision: **the start screen follows the log-in state in Riverpod, and sign-up opens on top of log-in with Flutter's `Navigator`.** No router package yet; a later phase can add one when there are more screens.
10. **New packages:** decision: **`flutter_riverpod`** (chosen in tech-stack.md), **`flutter_secure_storage`** (Decision 6), **`shared_preferences`** for the first-launch flag only (Decision 6), **`uuid`** for the `device_id`, and **`flutter_svg`** for the logo, which later screens use again.
11. **Font:** downloading Tajawal when the app runs would need internet and contact Google from the parent's phone. Decision: **the font files ship inside the app**, in weights 400, 500, 700 and 800, with their license.
12. **Differences from the designs** (the specs win):

    | Design | This phase | Why |
    |---|---|---|
    | No password minimum | "8 أحرف على الأقل" under the field | Roadmap outcome |
    | "نسيت كلمة المرور؟" link | Hidden | It would lead nowhere before 1.4 |
    | Name hint "أدخلي اسمك" | "الاسم الكامل" | Neutral wording (Decision 14) |
    | Splash line "تابع صحة طفلك" | "متابعة صحة طفلك" | Neutral wording (Decision 14) |
    | Email hint "mona@mail.com" on log-in | "name@example.com" on log-in and sign-up | No example name, and `example.com` belongs to nobody |
    | "البريد الإلكتروني غير صحيح" for any email problem | The same text for a bad address, and "البريد الإلكتروني مطلوب" when empty | An empty field isn't a wrong address |

13. **App name:** the splash design calls the app "نُمو". Decision: **the splash shows this name as designed. The app's title and its name on the phone don't change in this phase.**
14. **Neutral wording:** the app serves mothers and fathers, but the designs speak to a woman in one place and to a man in another. The rule for the whole app is in [tech-stack.md](../tech-stack.md#ui-designs), under *UI designs*. Decision: **no text in this phase uses a command or an ending that is only feminine or only masculine.** Use a noun ("تسجيل الدخول") or "يرجى" with a noun ("يرجى المحاولة"). The texts that change:

    | Where | Before | Now |
    |---|---|---|
    | Sign-up design, name hint | "أدخلي اسمك" (feminine) | "الاسم الكامل" |
    | Splash design, line under the name | "تابع صحة طفلك" (masculine) | "متابعة صحة طفلك" |
    | API message for too many attempts (`429`), from phase 1.1 | "محاولات كثيرة. حاول مرة أخرى بعد 60 ثانية." (masculine) | "محاولات كثيرة. يمكن المحاولة مرة أخرى بعد 60 ثانية." |

    The other texts in the four designs are already neutral and stay as designed. The API message is changed in Laravel, because the app shows the API's messages as they are. Its `code` and status stay the same, and this wording replaces the one in the 1.1 spec.
15. **How long the app waits for an answer:** on the Windows development computer, Docker reads Laravel's files from the Windows drive, so the local backend answers slowly. Measured on 2026-12-31: a log-in took 7–10 seconds with `curl`, but 21–34 seconds from the app on the emulator. The server spent most of that time waiting for files, not using the processor. Why it waits longer while the app runs isn't known. The app then said that there was no connection. Decision: **debug builds (`kDebugMode`) wait 30 seconds, and release builds keep 15.** Parents only get release builds, so they never wait longer for the error message. Requests can still take longer than 30 seconds, most often the first one after a pause, so open the health check just before testing.
