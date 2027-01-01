# Tech Stack

## Overview

```
┌──────────────────┐        HTTPS / JSON         ┌───────────────────────────┐
│  Flutter mobile  │ ──────────────────────────▶ │  Laravel API + Admin web  │
│  app (parents)   │ ◀────── FCM push ────────── │  dashboard                │
└──────────────────┘                             └─────────────┬─────────────┘
                                                               │
                   ┌────────────────────┬──────────────────────┼──────────────────────┐
                   ▼                    ▼                      ▼                      ▼
        ┌────────────────────┐ ┌─────────────────┐ ┌──────────────────────┐ ┌──────────────────┐
        │ PostgreSQL         │ │ Email service   │ │ Python meal-         │ │ Firebase Cloud   │
        │ (Supabase)         │ │ (SMTP)          │ │ recommendation svc   │ │ Messaging (FCM)  │
        └────────────────────┘ └─────────────────┘ └──────────────────────┘ └──────────────────┘
```

## Components

### Mobile app: Flutter
- **Language:** Dart, Flutter stable channel
- **Targets:** iOS and Android from one codebase
- **Talks to:** the Laravel REST API only, including sign-up, log-in, log-out, email verification, password reset and account deletion. It never talks to Supabase directly (no Supabase Auth, no database access). Every API call carries the device's Sanctum token.
- **State management:** Riverpod (`flutter_riverpod`), for state shared between screens and for data from the API. `setState` is fine for state local to one widget, such as showing or hiding a password. The package is added in phase 1.2, the first phase that needs it.
- **Push:** `firebase_messaging` for receiving FCM notifications
- **Charts:** a Flutter charting library for WHO height and weight curves
- **Localization:** Flutter `intl`; Arabic with RTL is the default from the start

### Backend API & admin dashboard: Laravel
- **Language:** PHP, Laravel 12
- **API:** versioned REST (`/api/v1/...`), JSON responses
- **Auth:** **Laravel Sanctum** for parents and admins. Sign-up, log-in, email verification, password reset, log-out and account deletion all go through the Laravel API.
  - **Mobile app:** Sanctum token auth, with one token per device.
  - **Admin dashboard:** Laravel session auth.
  - **Email verification and password reset:** Laravel generates a 6-digit code, stores it hashed in the `verification_codes` table with an expiry, and sends it through the external email service (SMTP).
  - **Roles** (parent or admin), deactivating and reactivating accounts, and deleting accounts are handled in Laravel. Deactivating or deleting an account revokes all its Sanctum tokens.
- **Admin dashboard:** server-rendered inside the same Laravel app with **Blade + Tailwind CSS** (not Filament), with role-based access for admins only. The admin screens are already designed in Google Stitch; the Stitch exports (HTML + Tailwind) are converted into Blade templates. Arabic with RTL is the default from the start. It manages users, vaccination rules, foods, allergies and developmental-stage content.
- **Responsibilities:** users and children, vaccine schedule generation and **rescheduling when a dose is delayed**, height/weight growth calculations against WHO standards (z-scores/percentiles), developmental-stage content, scheduling and sending reminders (vaccinations, monthly measurements, new stages)
- **Jobs & scheduling:** Laravel queues + scheduler for reminder dispatch

### Database: PostgreSQL (Supabase)
- Managed PostgreSQL hosted on Supabase. There is no local database.
- Laravel is the **only** client that writes app data (via Eloquent and migrations). Supabase is used as the PostgreSQL database only.
- Laravel migrations are the single source of truth for the app schema
- **Connection:** Laravel connects through the Supabase **Session pooler**, always over SSL (`sslmode=require`).
- **Data API:** the Supabase Data API is turned off in every Supabase project, so tables can't be reached without going through Laravel.
- **Environments:**

  | Environment | Database |
  |---|---|
  | Development | One **shared** Supabase dev project, used by both developers |
  | Automated tests | In-memory SQLite, created fresh for each test run |
  | Production | A separate Supabase project (Stage 7) |

- **Rules for the shared dev database.** Both developers migrate the same database from different branches, so:
  1. Before every `php artisan migrate`, run `php artisan migrate:status`. If the database has migrations that your branch doesn't have, the other developer migrated from their branch. Raise it and agree on the order before you migrate.
  2. Never run `migrate:fresh`, `migrate:reset`, `migrate:rollback` or `db:wipe` against it. They delete or undo both developers' work.
  3. Migrations only add (new tables, new nullable columns). Dropping, renaming or changing the type of a column needs the other developer's agreement first.
  4. Seeders are safe to run twice (`updateOrCreate`, not plain inserts).
  5. Two guards in the code back these rules up (added in phase 0.2), and must not be removed or bypassed: the destructive commands in rule 2 are blocked, and tests refuse to run on anything but in-memory SQLite.
- Holds WHO reference tables (LMS values) as seeded, versioned data

### Notifications: Firebase Cloud Messaging
- Laravel sends pushes to FCM using a service account
- A device token is stored per device in PostgreSQL, linked to the account currently logged in on it
- A device token belongs to the phone, not the person: on log-in it moves to the account now logged in, and it is deleted on log-out.
- Reminders are scheduled by Laravel. FCM only delivers them.

### Email: external SMTP service
- Laravel sends the email verification and password reset codes through an external email service over SMTP
- Called by Laravel only

### Meal recommendations: Python microservice
- **Language:** Python 3 with FastAPI
- **Called by:** Laravel only (internal, not exposed to the mobile app)
- **Safety rule:** meal safety filtering (by age and allergies) is done in **Laravel**, before the service is called. The Python service only ranks the safe meals Laravel sends it, and never adds meals.
- **Input:** the safe foods filtered by Laravel, with their properties, and the child's previous food ratings
- **Output:** the same safe foods, ranked, each with a short reason for suggesting it
- **Ranking:** content-based filtering with cosine similarity, built from the child's previous food ratings. This is a core part of the project from the start.

## UI designs

- **Stitch project:** "Remix of Arabic Baby Care Onboarding App Edited", project ID `14292862199377992446`. Use only this Stitch project. Never read or use screens from any other Stitch project, including the shared Arabic Baby Care Onboarding App, even if their names are similar.
- The screens in this **Google Stitch** project are the visual reference for the Flutter app and the admin dashboard: colors, fonts, spacing, corner radius, components and layout. Claude Code reads them through the Stitch connection.
- Each phase with UI lists the screens it uses in its requirements.md, under *UI designs*, with the screen names and this project ID.
- **Admin dashboard:** the Stitch HTML + Tailwind is converted into Blade templates.
- **Flutter:** the screens are rebuilt in Flutter to match the designs; the HTML is a reference only.
- Texts and behavior follow the specs. If a design differs from them, the specs win.
- **Neutral wording:** the app serves mothers and fathers, so its texts never use a feminine or masculine command, even where a Stitch design does. Use a noun ("تسجيل الدخول") or "يرجى" with a noun ("يرجى المحاولة مرة أخرى"). This includes the API messages that the app shows. Each spec lists the design texts it changes.

## Cross-cutting Standards

| Concern | Standard |
|---|---|
| Security | HTTPS everywhere; secrets in environment variables, never in git; encryption at rest via Supabase |
| Privacy | Minimal data collection; parent-initiated account deletion removes the parent's data and revokes all their Sanctum tokens |
| Testing | Laravel: Pest feature tests on in-memory SQLite; Flutter: unit + widget tests; Python: pytest |
| Medical data correctness | WHO calculations, schedule generation and delay rescheduling covered by tests against published reference values |
| Disclaimer | Health screens state that the app is a supporting information tool and does not replace consulting a doctor |
| API contract | Documented (OpenAPI) and versioned |
| Time zones | Store UTC; schedule reminders in the parent's local time zone |
| Source control | Git, small PRs aligned with roadmap phases |
| Dev environment | Laravel and the Python service run in Docker Compose against the shared Supabase dev database; Flutter is pinned with FVM (`.fvmrc`); library versions are locked by committed lockfiles; LF line endings enforced by `.gitattributes` (team uses macOS and Windows) |
