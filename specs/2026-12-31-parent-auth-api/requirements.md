# Requirements: Phase 1.1 Parent registration & login (API) with Sanctum

## Context

First phase of **Stage 1: Accounts & Admin Access** in [roadmap.md](../roadmap.md).

> **Outcome:** Register, log-in and log-out endpoints with Sanctum token auth (one token per device), with tests. Log-in checks the account's status, so it can refuse unverified accounts (added in 1.3) and deactivated accounts (added in 1.8) with a clear message.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Laravel | Serves the three endpoints and issues the Sanctum tokens |
| PostgreSQL (Supabase) | Stores the accounts (`users`, from phase 0.2) and the tokens (`personal_access_tokens`, new) |

The app doesn't change in this phase. Its log-in and sign-up screens come in 1.2 and use these endpoints.

Mission principle: **Privacy of child data.** Every later endpoint relies on this log-in to keep a parent's data from other parents. We ask only for a name, an email and a password.

Branch: `feature/1.1-parent-auth-api`

## Scope

### In scope

- Laravel Sanctum, with its `personal_access_tokens` table.
- Three endpoints under `/api/v1`:

  | Endpoint | Token needed | Request | Success |
  |---|---|---|---|
  | `POST /register` | No | `name`, `email`, `password` | `201` `{"user":{"id":1,"name":"…","email":"…"}}` |
  | `POST /login` | No | `email`, `password`, `device_id` | `200` `{"token":"…","user":{"id":1,"name":"…","email":"…"}}` |
  | `POST /logout` | Yes | nothing | `204`, no body |

  The app sends the token as `Authorization: Bearer <token>`.

- The rules for each field:

  | Field | Rules |
  |---|---|
  | `name` | Required, up to 255 characters |
  | `email` | Required, a valid address with a full domain (`mona@mail` is refused), up to 255 characters. Not used by another account (register only) |
  | `password` | Required. Register: at least 8 characters, and at most 72 bytes (Decision 6) |
  | `device_id` | Required, a UUID |

- Errors in Arabic, each with a fixed `code` that the app can check:

  | Situation | Status | Body |
  |---|---|---|
  | A field is missing or invalid | `422` | Laravel's own format: `message`, and `errors` by field |
  | Wrong password, or no account with this email | `401` | `{"code":"invalid_credentials","message":"البريد أو كلمة المرور غير صحيحة"}` |
  | Missing, wrong or revoked token | `401` | `{"code":"unauthenticated","message":"يرجى تسجيل الدخول."}` |
  | Too many attempts | `429` | `{"code":"too_many_attempts","message":"محاولات كثيرة. حاول مرة أخرى بعد 60 ثانية."}`, with the seconds left |

- One place in log-in that checks the account's status (Decision 5).
- The endpoints in `backend/openapi.yaml`, and Pest feature tests.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Sign-up and log-in screens, and storing the token and `device_id` on the phone. The sign-up screen must show the 8-character minimum (Decision 6) | 1.2 |
| Email verification, and refusing unverified accounts | 1.3 |
| Password reset. The new password follows the same rule (Decision 6) | 1.4 |
| Account deletion | 1.5 |
| Admin log-in | 1.6 |
| Parent and admin roles | 1.7 |
| Deactivating accounts, refusing them at log-in, and the account status column | 1.8 |
| Reading and editing the parent's own profile | 1.9 |
| FCM device tokens | 3.7 |
| HTTPS and the production server | Stage 7 |

## Decisions

1. **Owner:** the phase is small and backend only. Decision: **Tasneem implements it and runs the migration on the shared dev database. Montaha checks it on Windows.**
2. **Register returns no token:** from 1.3, an account must be verified before it can log in. Decision: **register returns the account only, and the app calls log-in separately.** 1.3 can then add verification without changing this response.
3. **One token per device:** the server needs to know which device is logging in. Decision: **the app creates a random UUID once, keeps it, and sends it as `device_id`. It is saved as the token's name.** Log-in first deletes every token with that `device_id`, for any account, so a phone has one valid token at most. The ID is random, so it says nothing about the phone or the parent.
4. **Token lifetime:** asking tired parents to log in again adds work, and the app must stay logged in to be useful. Decision: **tokens don't expire. They end at log-out**, and later when the account is deactivated or deleted. The cost: a lost phone stays logged in until then.
5. **Account status:** 1.3 and 1.8 each add a reason to refuse a log-in. Decision: **log-in calls one method, `ensureCanLogIn`, which refuses nobody yet.** It runs after the password is checked, so a stranger can't learn an account's status, and before a token is created. Later refusals answer `403` with their own `code`. No new column now.
6. **Password rule:** the sign-up design has one password field and shows no rules. Decision: **at least 8 characters, no other rule, and no confirmation field.** The minimum counts characters; the maximum counts bytes.
   - **Maximum:** bcrypt ignores anything after 72 bytes, and an Arabic letter takes 2 bytes, so a limit of 72 characters would let part of an Arabic password be ignored without warning. Register refuses a password over **72 bytes** with `422` and this message under `errors.password`: "كلمة المرور طويلة جدًا. الحد الأقصى 72 حرفًا إنجليزيًا أو 36 حرفًا عربيًا."
   - **For phase 1.2:** the design doesn't show the minimum, so the sign-up screen must show it before the parent submits the form.
7. **Email in lowercase:** PostgreSQL treats `Mona@mail.com` and `mona@mail.com` as different. Decision: **convert emails to lowercase before checking and saving them**, so one address can't have two accounts, and capitals don't matter at log-in.
8. **Too many attempts:** without a limit, passwords can be guessed. Decision: **5 failed log-ins per minute for each email and IP address together, and 10 registrations per minute for each IP address.** A successful log-in clears its count.
9. **What log-in reveals:** a different answer for an unknown email would show who has an account. Decision: **the same `401` for a wrong password and an unknown email, and the password hash is computed in both cases** so the response time doesn't show it either. Register does say when an email is taken, because the parent needs to know; its limit in Decision 8 slows down anyone trying many addresses.
10. **Installing Sanctum:** `php artisan install:api` would also create the API routes file, which phase 0.3 already set up. Decision: **install the package with Composer, and publish its config and migration.** Sanctum accepts tokens only (`'guard' => []`), because the dashboard uses Laravel sessions separately.
11. **API errors are always JSON:** without an `Accept: application/json` header, Laravel redirects a request with no token to a log-in page that doesn't exist, and answers `500`. Decision: **every error under `/api/*` is JSON, whatever the header.**
12. **Log-in error text:** the design says "البريد أو كلمة المرور غير صحيحة", and `lang/ar/auth.php` has another wording. Decision: **use the design's text.** It comes from the Stitch screen `تسجيل الدخول (حالة الخطأ - نسخة ٢) — Login Error` (`node_16459117785789840053`), in project `14292862199377992446`.

**Updated 2026-12-31:** the app's texts now use neutral wording (see *UI designs* in [tech-stack.md](../tech-stack.md#ui-designs)). Phase 1.2 changes the `too_many_attempts` message to "محاولات كثيرة. يمكن المحاولة مرة أخرى بعد 60 ثانية." Its `code` and status stay the same.
