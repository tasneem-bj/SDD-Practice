# Requirements: Phase 1.4 Password reset

## Context

Fourth phase of **Stage 1: Accounts & Admin Access** in [roadmap.md](../roadmap.md).

> **Outcome:** Parent resets a forgotten password with a 6-digit code that Laravel sends by email. The new password follows the sign-up rule (at least 8 characters, at most 72 bytes), and the screen shows the minimum.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Laravel | Emails and checks the code, changes the password, and ends the account's tokens |
| PostgreSQL (Supabase) | Stores the code, hashed, in `verification_codes` from [phase 1.3](../2027-01-01-email-verification/requirements.md). No migration is needed |
| Email (SMTP) | Delivers the code. During development, Mailpit receives it |
| Flutter app | The link on log-in and three new screens: email, code, new password |

Mission principles: **Privacy of child data** (only someone who can read the account's email can change its password) and **Simplicity for tired parents** (one short task per screen, and a mistake shows on the screen where it was made).

Branch: `feature/1.4-password-reset`

## Scope

### In scope

- Three new endpoints under `/api/v1`. None needs a token:

  | Endpoint | Request | Success |
  |---|---|---|
  | `POST /password/forgot` | `email` | `204`, no body. An email without an account is refused (Decision 4). Used for the first code and for resending |
  | `POST /password/check-code` | `email`, `code` | `204`, no body. The code is right, and still works |
  | `POST /password/reset` | `email`, `code`, `password` | `204`, no body. The password is changed and the code is used up |

- Their errors. Only `account_not_found` is new, with the message "لا يوجد حساب بهذا البريد الإلكتروني." The others exist since 1.3, with the same texts:

  | Situation | Status | `code` |
  |---|---|---|
  | `/password/forgot` for an email with no account | `404` | `account_not_found` |
  | Wrong code, or no code was sent to this email | `400` | `invalid_code` |
  | The code is over 10 minutes old, or had 5 wrong attempts | `400` | `expired_code` |
  | A new code is asked for too soon, or too many requests | `429` | `too_many_attempts` |
  | The email service fails during `/password/forgot` | `503` | `email_not_sent` |

  A missing or malformed field returns `422`, as in 1.1.

- A successful reset logs out every phone and verifies the account (Decisions 6 and 7).
- The "نسيت كلمة المرور؟" link on log-in, the three screens and the success dialog.
- The endpoints in `backend/openapi.yaml`, Pest feature tests, and Flutter unit and widget tests.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Resetting an admin's password from the dashboard | – |
| Refusing a deactivated account on the email screen. Accounts can't be deactivated before 1.8, which adds the refusal to `/password/forgot` (Decision 5) | 1.8 |
| Changing the password while logged in | – |
| An email that tells the parent that the password was changed | – |
| The real SMTP service | Stage 7 |

## UI designs

Stitch project: Remix of Arabic Baby Care Onboarding App Edited (`14292862199377992446`)

| Screen (as named in Stitch) | Screen ID | Used for |
|---|---|---|
| تسجيل الدخول — Login | `node_8306862521072226799` | Only the "نسيت كلمة المرور؟" link under the password |
| استعادة كلمة المرور (١/٣) — Reset Email | `node_5101697773416373555` | The email screen |
| تأكيد الرمز (٢/٣) — Reset Code | `node_6862424217276426494` | The code screen |
| تأكيد الرمز (انتهاء الصلاحية) — Reset Code Expired | `node_7192558170745086426` | The code screen after `expired_code` |
| كلمة المرور الجديدة (٣/٣) — New Password | `node_97494343364616163` | The new password screen |
| كلمة المرور الجديدة (خطأ التطابق) — New Password Error | `node_4237889851992842734` | The two passwords don't match |
| كلمة المرور الجديدة (نجاح) — New Password – Success | `node_6632372821753196013` | The success dialog |

## Decisions

1. **Owner:** the phase needs the API first, then the app, and Tasneem did 1.3. Decision: **Montaha implements the API and the app, and checks them on Windows with the Android emulator. Tasneem checks the main flows on macOS with the iOS simulator.**
2. **When the code is checked:** the design asks for the code and the new password on two screens. Checking only on save would let a parent type a new password before learning that the code is wrong. Decision: **the code is checked on its own screen, and again on save.** The check doesn't use up the code. The app keeps the code in memory and sends it with the new password, so the server needs no second secret such as a reset token.
   - Wrong attempts on both endpoints count together, up to 5. A right code isn't an attempt, and checking it doesn't extend its 10 minutes.
   - If save answers `invalid_code` or `expired_code`, the app goes back to the code screen and shows the message there. The new password then has to be typed again.
   - If save works but its answer is lost, a second try gets `invalid_code`, because the code is used up. The new password already works at log-in. We accept this rare case.
3. **Code rules:** the same risks as in 1.3. Decision: **the same rules: 10 minutes, 5 wrong attempts, stored with `Hash::make`, and at most one code per minute and 5 per hour for each email address.** The row has the `purpose` `reset_password`. Each endpoint also accepts 10 requests per minute for each IP address.
   - The limits are counted **separately for each purpose**. Otherwise a parent who just got a verification code would have to wait before asking for a reset code.
   - A code for one purpose never works for the other.
   - The sending and checking code moves out of `EmailVerification` into a service that both purposes use, so the rules exist once. Laravel's own password broker isn't used: it sends links, not 6-digit codes.
4. **Email with no account:** a parent who mistyped the address would wait for a code that never comes. Decision: **`/password/forgot` answers `404` `account_not_found`, and the app shows the message on the email screen and doesn't open the code screen.** This shows who has an account, but register already does, by saying that an email is taken, so hiding it here would add no real protection.
   - No code is sent, so the limits per email address don't count, and the parent can correct the address at once. The limit of 10 requests per minute for each IP address still applies.
   - `/password/check-code` and `/password/reset` answer `invalid_code` for such an email. The app never gets that far.
   - `/email/resend` and `/email/verify` keep their answers from 1.3.
5. **Deactivated account:** it couldn't log in after a reset, so a code would be useless. Decision: **it is refused like an email with no account: a message on the email screen, no code and no code screen.** No account can be deactivated before 1.8, so this phase only prepares for it: `/password/forgot` refuses accounts in one place, where 1.8 adds the check with its own `code` and message, and the email screen already shows the message of any refusal. 1.8 must also make `/password/reset` refuse an account that is deactivated after its code was sent.
   - The code screen therefore opens only when a code was sent, and keeps the design's text "أرسلنا رمزاً إلى بريدك".
6. **Phones already logged in:** the parent may be resetting because someone else knows the password. Decision: **a reset deletes all the account's Sanctum tokens.** Each phone shows log-in after its next request to the API (Decision 7 of [phase 1.2](../2026-12-31-parent-auth-screens/requirements.md)). Until 1.9 or 2.5 the logged-in screen makes no request except log-out, so an open phone may still show the greeting.
7. **Unverified accounts:** 1.3 left this to us (its Decision 11). Decision: **a reset also verifies the account**, because the code proves that the parent reads that email. A leftover `verify_email` code is deleted. This also returns an account to its owner when a stranger signed up with that address.
8. **All or nothing:** decision: **the new password, the verification, the deleted tokens and the deleted codes are saved in one transaction.** The password is checked first, so one that is too short answers `422` and doesn't touch the code.
9. **Password rule:** the design's checklist has "٨ أحرف على الأقل" and "تحتوي على أرقام", but the roadmap asks for the sign-up rule, which needs no digits. Decision: **the checklist has one line, "8 أحرف على الأقل", always visible.** Its mark is an empty circle, and turns into the mint check once there are 8 characters. A password over 72 bytes shows the sign-up message under the field. The old password is accepted as the new one.
10. **Confirming the password:** the design has a second field. Decision: **only the app compares the two, when "حفظ" is tapped.** The API gets one `password`, as in register. Both fields can show what is typed.
11. **After the reset:** the app could log in by itself, as after the email code. Decision: **the success dialog, as designed, then log-in with the email filled in.** Typing the new password once helps the parent to remember it. The dialog doesn't close by tapping outside, and the phone's back gesture also leads to log-in.
12. **Moving between the screens:** decision: **"العودة إلى تسجيل الدخول" always leads to log-in with the email filled in, and the phone's back gesture goes back one screen.** That way a mistyped email can be corrected. The email screen starts with the email typed on log-in, if there is one.
13. **Expired code:** in the design, the main button becomes "إعادة الإرسال" and the small resend link disappears. Decision: **as designed, and the button respects the same 01:00 countdown.** A code can die from 5 wrong attempts within its first minute, when the server would refuse a new one. After a new code is sent, "تأكيد" and the small link return. The verification screen from 1.3 doesn't change.
14. **Differences from the designs** (the specs win):

    | Design | This phase | Why |
    |---|---|---|
    | "أدخلي بريدك وسنرسل لك رمزاً" | "سنرسل رمزًا إلى بريدك الإلكتروني" | Neutral wording |
    | "أدخلي رمز التحقق" | "رمز التحقق" | Neutral wording |
    | "انتهت صلاحية الرمز. اضغط «إعادة الإرسال» ليصلك رمز جديد." | "انتهت صلاحية الرمز. يمكن طلب رمز جديد." | Neutral wording, and the API's text from 1.3 |
    | The countdown starts at 00:45 | It starts at 01:00 | One code per minute (Decision 3) |
    | "تحتوي على أرقام" | Removed | Decision 9 |
    | No message after resending | "أرسلنا رمزًا جديدًا إلى بريدك." in the green box | As in 1.3 |
    | "٨ أحرف على الأقل" | "8 أحرف على الأقل" | The same text and digits as sign-up |
    | Email hint "mona@mail.com" | "name@example.com" | As on log-in |

    The other texts are already neutral and stay as designed.
