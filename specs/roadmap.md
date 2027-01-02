# Roadmap

High-level build order in **very small phases**. Each phase should be shippable and testable on its own. Admin dashboard work is delivered alongside the parent feature that needs it.

**Owner** is the developer who implements the phase: Tasneem, Montaha, or Both (the phase's plan.md then gives an owner per task group). TBD until the work is divided.

Order: **Foundation → Accounts & admin → Child profile → Vaccines → Nutrition → Growth → Developmental stages → Polish**

---

## Stage 0: Foundation

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 0.1 | Repo & project skeletons ✅ | Laravel app, Flutter app and Python service scaffolded; each runs locally | TBD |
| 0.2 | Database connection ✅ | Laravel connected to the shared Supabase dev database; first migration runs; Pest tests run on in-memory SQLite | Montaha |
| 0.3 | Health check ✅ | `GET /api/v1/health` returns OK; Flutter app calls it and shows the result | Tasneem |
| 0.4 | CI basics ✅ | Tests and lint run automatically for all three projects | TBD |
| 0.5 | Arabic & RTL setup ✅ | Flutter app and Laravel admin dashboard set to Arabic with RTL from the start | TBD |

## Stage 1: Accounts & Admin Access

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 1.1 | Parent registration & login (API) with Sanctum ✅ | Register, log-in and log-out endpoints with Sanctum token auth (one token per device), with tests. Log-in checks the account's status, so it can refuse unverified accounts (added in 1.3) and deactivated accounts (added in 1.8) with a clear message | Tasneem |
| 1.2 | Parent auth screens (mobile) ✅ | Sign up, log in, log out in Flutter through the Laravel API; API calls carry the Sanctum token. The sign-up screen shows the 8-character password minimum before the parent submits the form | Montaha |
| 1.3 | Email verification ✅ | Laravel sends a 6-digit code to the parent's email (SMTP); the account is verified when the code is entered. Log-in is refused for an unverified account, with a clear message | Tasneem |
| 1.4 | Password reset ✅ | Parent resets a forgotten password with a 6-digit code that Laravel sends by email. The new password follows the sign-up rule (at least 8 characters, at most 72 bytes), and the screen shows the minimum | Montaha |
| 1.5 | Account deletion ✅ | Parent deletes their account: Laravel removes their data and revokes all their Sanctum tokens | Tasneem |
| 1.6 | Admin login & dashboard shell | Admin logs in with Laravel session auth; admin-only web dashboard with an empty home page | TBD |
| 1.7 | Roles | Parent vs admin roles, stored in Laravel, enforced on API and dashboard | TBD |
| 1.8 | User management (admin) | Admin lists users with search and a status filter, and views, deactivates, reactivates and deletes them (deleting asks for confirmation first); deactivating or deleting revokes all the user's Sanctum tokens. Log-in is refused for a deactivated account, with a clear message. Password reset is refused too: no code is sent, and a new password is not saved if the account was deactivated after the code was sent. Viewing a user does not show the children's health data | TBD |
| 1.9 | Account screen & edit own profile | The "حسابي" screen replaces the temporary logged-in screen, with log-out and account deletion (1.5). From it, the parent edits their own data: the name can be edited, the email is read-only. Later phases add their own rows to it, such as the children and the reminder settings | TBD |

## Stage 2: Child Profile

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 2.1 | Child model & API | Create, read, update and delete a child (name, birth date, sex). Deleting a child hides the profile and stops its notifications; the parent can restore it within 30 days, then it is deleted permanently | TBD |
| 2.2 | National vaccination schedule seed | A Laravel seeder loads the national vaccination schedule (visits and their vaccines), so recording past visits can use it. Admin screens for managing vaccination rules stay in 3.1 | TBD |
| 2.3 | Add child screen | Parent adds a child in the app and can record past vaccination visits | TBD |
| 2.4 | Multiple children | Parent switches between children | TBD |
| 2.5 | Home screen | Simple home screen: an empty state with an "add child" button when the parent has no children, and the children row once children exist. The bottom navigation leads to it and to "حسابي" (1.9). Phase 7.1 completes it with the cards | TBD |
| 2.6 | My children list | "My children" screen listing the parent's children, with the active child marked | TBD |
| 2.7 | Child profile | Unified child profile screen | TBD |
| 2.8 | Edit & delete child | Parent edits a child's data and deletes the child from the edit screen | TBD |
| 2.9 | Allergy catalogue (admin) | Admin manages the list of food allergies, including cross allergies. A Laravel seeder loads the initial allergy list, and the admin manages it from the dashboard | TBD |
| 2.10 | Allergies on profile | Parent tags the child's allergies. The allergy step is added to the add-child flow, as in the design, and the allergies can be edited from the child profile | TBD |
| 2.11 | Age guard | Adding a child older than 36 months is rejected with a message that explains the reason | TBD |
| 2.12 | Deleted children screen | Parent sees deleted children and restores one within 30 days | TBD |

## Stage 3: Vaccinations

> The vaccination model (visits and doses, their wording and the rescheduling rules) is not final yet. It will be decided in the Stage 3 specs.

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 3.1 | Vaccination rules (admin) | Admin creates vaccines and doses with age offsets and minimum intervals between doses | TBD |
| 3.2 | Schedule generation (API) | Child's birth date produces a dated schedule; tested against the reference schedule | TBD |
| 3.3 | Schedule screen | Vaccinations organized by visits (each visit has its vaccines), with four statuses: تمت (done), ناقصة (incomplete), متأخرة (late), قادمة (upcoming) | TBD |
| 3.4 | Mark as given | Parent records a dose as given (date) | TBD |
| 3.5 | Reschedule on delay | When a dose is given late or missed, the following doses are recalculated from the rules; tested | TBD |
| 3.6 | Notification permission screen | Shown after adding the first child and on the first login on a new device. Refusing does not block the parent; notifications then stay inside the app only | TBD |
| 3.7 | Device token registration | App registers its FCM token with the API | TBD |
| 3.8 | Vaccine reminders | Scheduler sends reminders before the due date and when overdue, using the updated schedule | TBD |
| 3.9 | Reminder preferences | Parent turns reminders on or off | TBD |
| 3.10 | Notification log | In-app list of the parent's notifications, including those not delivered to the phone | TBD |

## Stage 4: Nutrition

> Decided in our use cases; the Stage 4 specs follow these:
> - **New foods only:** foods the child has already accepted are excluded from suggestions.
> - **Python service:** receives the safe foods with their properties and the child's past ratings, and returns each food with a short reason for suggesting it.
> - **Cross allergies:** meals linked to the child's cross allergies are hidden too.
> - **Rejected foods:** a rejected food comes back 7 days after the rejection. At the 10th rejection it comes back after 90 days, and the rejection counter resets. The parent can show it earlier from "rated foods".
> - **Age range:** nutrition covers 6 to 36 months. Under 6 months, a message explains that complementary feeding starts at 6 months.
> - **No safe food left:** a message replaces the empty list and suggests reviewing the allergies or asking a doctor.
>
> Still open, to decide in the Stage 4 specs: a meal with missing allergen data, the order for a child with no ratings, and what happens if the Python service is down.

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 4.1 | Food catalogue (admin) | Admin creates foods and meals with minimum age, ingredients and linked allergies | TBD |
| 4.2 | Laravel: safe filter | Laravel filters meals by the child's age and allergies; tested so no unsafe meal ever appears | TBD |
| 4.3 | Food rating (API) | API to rate a food as accepted or rejected; a "rated foods" list; rejected foods are hidden from suggestions and come back after 7 days, or after 90 days at the 10th rejection. Enough for the Python ranking (4.4) to work and be tested | TBD |
| 4.4 | Python ranking & integration | Laravel sends only the safe meals to the FastAPI service, which ranks them with content-based filtering (cosine similarity) built from the child's previous food ratings | TBD |
| 4.5 | Meal suggestions screen | Parent sees suggested meals for the child | TBD |
| 4.6 | Meal details | Ingredients, preparation and allergy info, with a rating button (accepted or rejected) | TBD |

## Stage 5: Growth Tracking

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 5.1 | WHO reference data | WHO height-for-age, weight-for-age and weight-for-length/height tables seeded and versioned | TBD |
| 5.2 | Log measurement (API) | Store height (length) and weight by date | TBD |
| 5.3 | Log measurement screen | Parent enters, corrects or deletes a measurement | TBD |
| 5.4 | Z-score & percentile calc | API computes WHO z-scores and percentiles; tested against WHO values | TBD |
| 5.5 | Growth chart | Child's points plotted on WHO percentile curves | TBD |
| 5.6 | Out-of-range alerts | When growth goes out of the normal range, the parent gets a push notification and sees a "consult your doctor" note | TBD |
| 5.7 | Monthly measurement reminders | Monthly push to record height and weight | TBD |

## Stage 6: Developmental Stages

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 6.1 | Stage content (admin) | Admin defines age stages (month ranges) and their guidance cards | TBD |
| 6.2 | Current stage (API) | API returns the child's current stage and its cards based on age | TBD |
| 6.3 | Stage cards screen | Parent browses guidance cards for the current stage and earlier ones | TBD |
| 6.4 | New-stage reminders | Push when the child enters a new stage | TBD |

## Stage 7: Polish & Launch Readiness

| # | Phase | Outcome | Owner |
|---|---|---|---|
| 7.1 | Home dashboard | Completes the home screen from 2.5 with the cards: next vaccine, latest growth point, current stage card | TBD |
| 7.2 | Disclaimer | "Supporting information tool, not a substitute for a doctor" shown at onboarding and on health screens | TBD |
| 7.3 | Arabic & RTL review | Review the Arabic texts and the RTL direction (arrows, alignment, dates and numbers) | TBD |
| 7.4 | Stage card publishing | Admin publishes or hides developmental stage cards | TBD |
