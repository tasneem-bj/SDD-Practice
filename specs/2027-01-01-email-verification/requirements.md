# Requirements: Phase 1.3 Email verification

## Context

Third phase of **Stage 1: Accounts & Admin Access** in [roadmap.md](../roadmap.md).

> **Outcome:** Laravel sends a 6-digit code to the parent's email (SMTP); the account is verified when the code is entered. Log-in is refused for an unverified account, with a clear message.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Laravel | Creates, emails and checks the codes, and refuses unverified accounts at log-in |
| PostgreSQL (Supabase) | Stores the codes, hashed (`verification_codes`, new). `users.email_verified_at` already exists |
| Email (SMTP) | Delivers the code. During development, Mailpit receives it (Decision 2) |
| Flutter app | The code screen, between sign-up and log-in |

Mission principles: **Privacy of child data** (an account belongs to someone who can read its email) and **Simplicity for tired parents** (the password is typed once, and the app logs in by itself after the code).

Branch: `feature/1.3-email-verification`

## Scope

### In scope

- A 6-digit code by email after sign-up, valid for 10 minutes.
- Two new endpoints under `/api/v1`. Neither needs a token:

  | Endpoint | Request | Success |
  |---|---|---|
  | `POST /email/verify` | `email`, `code` | `204`, no body. The account is verified |
  | `POST /email/resend` | `email` | `204`, no body, also when there is nothing to send (Decision 8) |

- Changes to two endpoints from [phase 1.1](../2026-12-31-parent-auth-api/requirements.md):

  | Endpoint | Change |
  |---|---|
  | `POST /register` | Also sends a code. The request and the `201` answer stay the same |
  | `POST /login` | With the right password but an unverified account: sends a code (Decision 3) and answers `403` `email_unverified`. No token is created |

- The new errors, in Arabic, each with a fixed `code`:

  | Situation | Status | Body |
  |---|---|---|
  | Log-in to an unverified account | `403` | `{"code":"email_unverified","message":"يرجى تأكيد البريد الإلكتروني قبل تسجيل الدخول."}` |
  | Wrong code, or nothing to verify for this email | `400` | `{"code":"invalid_code","message":"الرمز غير صحيح."}` |
  | The code is over 10 minutes old, or had 5 wrong attempts | `400` | `{"code":"expired_code","message":"انتهت صلاحية الرمز. يمكن طلب رمز جديد."}` |
  | A new code is asked for too soon (Decision 7) | `429` | The existing `too_many_attempts` body, with the seconds left |
  | The email service fails during `/email/resend` | `503` | `{"code":"email_not_sent","message":"تعذّر إرسال الرمز. يرجى المحاولة مرة أخرى."}` |

  A missing or malformed field returns `422`, as in 1.1.

- The code screen in the app, opened after sign-up and by an `email_unverified` log-in.
- Mailpit in `compose.yaml`, for both developers.
- The endpoints in `backend/openapi.yaml`, Pest feature tests, and Flutter unit and widget tests.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Resetting a forgotten password with a code. It reuses the `verification_codes` table and the code field | 1.4 |
| Deactivated accounts at log-in | 1.8 |
| Changing the email address (it is read-only) | – |
| The real SMTP service, its account and the sender's domain | Stage 7 |

## UI designs

Stitch project: Remix of Arabic Baby Care Onboarding App Edited (`14292862199377992446`)

| Screen (as named in Stitch) | Screen ID | Used for |
|---|---|---|
| تأكيد الحساب — Email Verification | `node_8260090447932764978` | The code screen |
| تأكيد الرمز (انتهاء الصلاحية) — Reset Code Expired | `node_7192558170745086426` | Only the red error box above the code, and the empty code boxes. The rest of this screen is for 1.4 |

## Decisions

1. **Owner:** the phase needs the API first, then the app. Decision: **Tasneem implements both and checks them on macOS with the iOS simulator. Montaha checks the main flows on Windows with the Android emulator.**
2. **Email during development:** test accounts use made-up `@example.com` addresses, which can't receive email, and a real service needs an account and a secret. Decision: **Mailpit, a small SMTP inbox in Docker Compose.** Laravel sends to it over SMTP, as it will to the real service, and every email shows at http://localhost:8025. Nothing leaves the computer. The real service is chosen in Stage 7, and then only the `MAIL_*` settings change.
   - Each developer sees only the emails sent by their own backend, although the database is shared.
   - The current setting, `MAIL_MAILER=log`, would write codes to the log file, so it is replaced.
3. **Log-in to an unverified account:** a parent may close the app before entering the code. Decision: **with the right password, log-in emails a new code, and the app opens the code screen.** It sends none if one was sent in the last minute, so the code already in the inbox keeps working. With a wrong password the answer stays `401` `invalid_credentials`, so a stranger can't learn that the account is unverified.
4. **After the code:** `/email/verify` could return a token, but then two endpoints would create tokens. Decision: **it returns no token; the app logs in with the email and password it already has.** They are kept in memory while the code screen is open, and the password is never saved. If only this log-in fails, the app opens log-in with the email filled in and "تم تأكيد حسابك. يمكنك الآن تسجيل الدخول."
   - This replaces the direct log-in after sign-up from [phase 1.2](../2026-12-31-parent-auth-screens/requirements.md) (its Decision 2), and its message "تم إنشاء حسابك…".
5. **The table:** phase 1.4 needs the same kind of code. Decision: **`verification_codes` has a `purpose` column (`verify_email` now), and one row per account and purpose.** A new code replaces the old one, so only the last email works. The row is deleted once the code is used.
6. **Guessing the code:** 6 digits are a million combinations. Decision: **a code lasts 10 minutes and dies at the 5th wrong attempt.** It comes from `random_int`, and is stored with `Hash::make`, never in plain text. The code is not in the email's subject, which shows on a locked phone.
7. **Sending too often:** anyone could make Laravel fill a parent's inbox, and each new code gives 5 more guesses. Decision: **at most one code per minute and 5 per hour for each email address**, counted together for sign-up, log-in and resend. Each of the two new endpoints also accepts 10 requests per minute for each IP address. At a limit, `/email/resend` answers `429`; log-in still answers `403`, without sending.
8. **What the endpoints reveal:** a different answer for an unknown email would show who has an account. Decision: **resend answers `204` for an unknown or already verified email, and verify answers `invalid_code`.** The one-minute limit counts for unknown emails too. `expired_code` does show that an account is waiting for its code. We accept that, because the parent needs to know, and register already says when an email is taken.
9. **When the email can't be sent:** the account already exists by then. Decision: **sign-up and log-in answer as usual and the failure is logged, without the code. Resend answers `503`.** A failed send doesn't count towards the limits, so the server accepts another try at once. The app can't tell that the email after sign-up or log-in failed, so its first countdown runs all the same; after a `503`, the resend button stays on. Laravel waits 10 seconds at most for the email service, less than the app's 15 (Decision 15 of 1.2).
10. **Sending in the request, not a queue:** a queue needs a worker process, and Docker Compose has none yet. Decision: **the email is sent during the request.** Reminders (3.8) bring the queue worker, and this can move to it then.
11. **An email used by an unverified account:** someone can sign up with another person's address. If a new sign-up replaced the password, a stranger could swap it just before the owner enters the code. Decision: **register still says that the email is taken, and never changes the existing account.** A parent who remembers the password logs in and gets a code. Otherwise password reset (1.4) proves who owns the email; the 1.4 spec must decide that a reset also verifies the account.
12. **Accounts that already exist:** the accounts in the shared dev database (6 on 2027-01-01) are unverified test accounts. Decision: **no migration marks them as verified.** They get a code at their next log-in, in Mailpit. Phones already logged in stay logged in, because the check is only at log-in.
13. **The code field:** six separate fields make pasting, deleting and screen readers difficult. Decision: **one text field, drawn as six boxes.** It opens the number keyboard, accepts a pasted code, and offers a code that the phone recognizes (`AutofillHints.oneTimeCode`). Arabic digits (٠–٩) are turned into 0–9. The boxes fill from left to right, as in the design. It is a shared widget, because 1.4 uses it.
14. **Differences from the designs** (the specs win):

    | Design | This phase | Why |
    |---|---|---|
    | The back arrow returns to sign-up | It returns to log-in, with the email filled in. Its label is "العودة إلى تسجيل الدخول" | The account exists, so sending the sign-up form again would say that the email is taken |
    | The countdown starts at 00:45 | It starts at 01:00 | The limit is one code per minute (Decision 7) |
    | "انتهت صلاحية الرمز. اضغط «إعادة الإرسال» ليصلك رمز جديد." | "انتهت صلاحية الرمز. يمكن طلب رمز جديد." | Neutral wording: "اضغط" speaks to a man |
    | No message after resending | "أرسلنا رمزًا جديدًا إلى بريدك." in the green box | Otherwise nothing shows that it worked |

    The other texts of the code screen are already neutral and stay as designed.
15. **The cache during development:** the limits in Decision 7 are counted in the cache, which phase 0.2 put in the shared database. Each query to Supabase takes 0.3 to 0.8 seconds from our computers, and counting one code takes 12 queries. Measured on macOS on 2027-01-01: sign-up took 8–15 seconds, and once 63, longer than the app waits. Decision: **`CACHE_STORE=file` in development.** This replaces the cache part of Decision 5 of phase 0.2; sessions stay in the database. The limits are then counted per computer, like the inbox in Decision 2. Production chooses its own cache in Stage 7.
