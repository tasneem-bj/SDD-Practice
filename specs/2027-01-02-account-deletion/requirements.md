# Requirements: Phase 1.5 Account deletion

## Context

Fifth phase of **Stage 1: Accounts & Admin Access** in [roadmap.md](../roadmap.md).

> **Outcome:** Parent deletes their account: Laravel removes their data and revokes all their Sanctum tokens.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Laravel | Checks the password, then deletes the account, its tokens and its codes |
| PostgreSQL (Supabase) | Deletes the rows that belong to the account. No migration is needed |
| Flutter app | A "حذف الحساب" button, the dialog that asks for the password, and the message on log-in |

Mission principle: **Privacy of child data** ("let parents delete it"). The data is really deleted, not hidden.

Branch: `feature/1.5-account-deletion`

## Scope

### In scope

- One new endpoint under `/api/v1`, which needs a token:

  | Endpoint | Request | Success |
  |---|---|---|
  | `POST /account/delete` | `password` | `204`, no body. The account and its data are gone |

- Its errors. None has a new `code`:

  | Situation | Status | Body |
  |---|---|---|
  | The password is missing | `422` | `errors.password`, as in 1.1 |
  | The password is wrong | `422` | `errors.password`: "كلمة المرور غير صحيحة." |
  | 5 wrong passwords within a minute | `429` | `too_many_attempts` |
  | No valid token | `401` | `unauthenticated` |

- The "حذف الحساب" button on the temporary logged-in screen, the dialog, and the snackbar on log-in.
- The endpoint in `backend/openapi.yaml`, Pest feature tests, and Flutter unit and widget tests.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Blocking an admin from deleting their own account here. There are no roles yet | 1.7 |
| An admin deleting a parent's account | 1.8 |
| Deleting one child, with 30 days to restore | 2.1, 2.8 |
| Deleting the children and their data with the account. Those tables don't exist yet; the phases that add them follow Decision 4 | 2.1 and later |
| Deleting the phone's FCM token with the account | 3.7 |
| The "حسابي" screen, where the design puts the button | Not in the roadmap yet (Decision 2) |
| Restoring a deleted account, or an email that confirms the deletion | – |

## UI designs

Stitch project: Remix of Arabic Baby Care Onboarding App Edited (`14292862199377992446`)

| Screen (as named in Stitch) | Screen ID | Used for |
|---|---|---|
| حذف الحساب نهائياً — Delete Account | `node_190414208693196733` | The dialog. The screen behind it isn't built |
| حسابي (الأطفال المحذوفون) — Account | `node_1604541059395875416` | Only the text and color of the "حذف الحساب" row, for the button |

The snackbar has no design in Stitch (Decision 7).

## Decisions

1. **Owner:** the phase is small, and the two developers have been taking turns. Decision: **Tasneem implements the API and the app, and checks everything on macOS with the iOS simulator. Montaha checks the main flows on Windows with the Android emulator.**
2. **Where the button is:** the design puts it on the "حسابي" screen, which doesn't exist and which no roadmap phase builds. Decision: **a text button under log-out on the temporary logged-in screen.** The dialog is its own file, so that it can move to "حسابي" unchanged. Phase 2.5 replaces the temporary screen, so "حسابي" needs a place in the roadmap before then. Otherwise parents lose the button.
3. **Confirming:** the deletion is permanent, and anyone holding the unlocked phone could tap a button. Decision: **one dialog that asks for the password, as designed, and the API checks it.** There is no second question after it.
   - A wrong password is an error of the `password` field (`422`), so it shows under the field. It isn't a `401`, which means that the log-in has ended.
   - 5 wrong passwords within a minute block the endpoint for that account until the minute is over, even for the right password. Otherwise someone with the phone could keep guessing. The count is per account, separate from log-in.
4. **What is deleted:** decision: **everything that belongs to the account, at once and permanently, in one transaction.** If one part fails, nothing is deleted.
   - Sanctum tokens have no foreign key to `users`, so the code deletes them. This logs out every phone.
   - `verification_codes` already has `cascadeOnDelete`, so the database deletes those rows.
   - **Rule for later phases:** every table with a parent's or a child's data has a foreign key with `cascadeOnDelete`, leading back to `users`. Its phase adds a test that deleting the account empties it. This also covers children hidden by 2.1, which a model's own delete could miss.
   - The deletion is a service, so that 1.8 uses the same code.
5. **The endpoint's form:** `DELETE /account` would be the usual form, but the request has to carry a password, and some proxies drop the body of a `DELETE`. Decision: **`POST /account/delete`**, in the style of the other auth endpoints.
6. **The same email again:** decision: **it is free at once.** Signing up with it creates a new, empty account. The limits on codes for each address from 1.3 still count, so a sign-up within a minute of the last code has to wait for the resend button.
7. **After the deletion:** the design opens sign-up with no message, so the parent wouldn't know that it worked. Decision: **log-in opens directly, with a snackbar at the bottom: "تم حذف الحساب نهائياً".** Log-in is already the app's first screen when logged out, and it links to sign-up. The snackbar closes by itself after 4 seconds, uses the app's navy (`onSurface`) with white text, and the log-in fields are empty.
8. **When the deletion fails:** log-out ends on the phone even without a connection, but here that would suggest that the data is gone. Decision: **the parent stays logged in until the API confirms the deletion.** Without a connection, or with a `429`, the dialog stays open with the message in the red box.
   - If the deletion works but its answer is lost, the next try gets `401`, and the app opens log-in without the snackbar. The app can't tell this from a token that ended for another reason, so it doesn't claim a deletion. We accept this rare case.
9. **Closing the dialog:** decision: **"إلغاء" and the phone's back gesture close it; a tap outside doesn't.** While the request runs, nothing closes it, because it can't be cancelled any more.
10. **Other phones:** their tokens end at once, and each one shows log-in after its next request to the API. As in Decision 6 of [phase 1.4](../2027-01-01-password-reset/requirements.md), the temporary screen makes no request by itself, so an open phone may still show the greeting.
11. **What stays on the phone:** decision: **the saved log-in is deleted, and the `device_id` stays**, as after log-out. It is a random number that belongs to the phone, and the server no longer links it to anyone.
12. **Differences from the designs** (the specs win):

    | Design | This phase | Why |
    |---|---|---|
    | "أدخلي كلمة المرور للتأكيد" inside the field | "كلمة المرور للتأكيد" as a label above it | Neutral wording, and the label stays visible while typing, as in our other fields |
    | A lock icon in the field | No icon | The same password field as on the other screens |
    | No errors | The field's error under it, other errors in the red box above it | As on the other forms |
    | "حذف الحساب" is a row with icons | A text button in the same color | The screen is temporary (Decision 2) |
    | Opens sign-up | Opens log-in with a snackbar | Decision 7 |

    The dialog's title, its text "سيُحذف حسابك وكل ملفات أطفالك، ولا يمكن استرجاعها" and its buttons "حذف نهائياً" and "إلغاء" are neutral and stay as designed. The text mentions the children already, so that it is right when Stage 2 adds them.
