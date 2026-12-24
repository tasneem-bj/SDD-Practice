# Tech Stack

## Overview

```
┌──────────────────┐        HTTPS / JSON         ┌───────────────────────────┐
│  Flutter mobile  │ ──────────────────────────▶ │  Laravel API + Admin web  │
│  app (parents)   │ ◀────── FCM push ────────── │  dashboard                │
└──────────────────┘                             └─────────────┬─────────────┘
                                                               │
                                     ┌─────────────────────────┼──────────────────────┐
                                     ▼                         ▼                      ▼
                          ┌────────────────────┐   ┌──────────────────────┐  ┌──────────────────┐
                          │ PostgreSQL         │   │ Python meal-         │  │ Firebase Cloud   │
                          │ (Supabase)         │   │ recommendation svc   │  │ Messaging (FCM)  │
                          └────────────────────┘   └──────────────────────┘  └──────────────────┘
```

## Components

### Mobile app: Flutter
- **Language:** Dart, Flutter stable channel
- **Targets:** iOS and Android from one codebase
- **Talks to:** the Laravel REST API only (never the database directly)
- **Push:** `firebase_messaging` for receiving FCM notifications
- **Charts:** a Flutter charting library for WHO height and weight curves
- **Localization:** Flutter `intl`; Arabic with RTL is the default from the start

### Backend API & admin dashboard: Laravel
- **Language:** PHP, current Laravel LTS/stable
- **API:** versioned REST (`/api/v1/...`), JSON responses
- **Auth:** Laravel Sanctum, with token auth for mobile and session auth for the admin dashboard
- **Admin dashboard:** server-rendered inside the same Laravel app with **Blade + Tailwind CSS** (not Filament), with role-based access for admins only. The admin screens are already designed in Google Stitch; the Stitch exports (HTML + Tailwind) are converted into Blade templates. Arabic with RTL is the default from the start. It manages users, vaccination rules, foods, allergies and developmental-stage content.
- **Responsibilities:** users and children, vaccine schedule generation and **rescheduling when a dose is delayed**, height/weight growth calculations against WHO standards (z-scores/percentiles), developmental-stage content, scheduling and sending reminders (vaccinations, monthly measurements, new stages)
- **Jobs & scheduling:** Laravel queues + scheduler for reminder dispatch

### Database: PostgreSQL (Supabase)
- Managed PostgreSQL hosted on Supabase
- Laravel is the **only** client that writes to it (via Eloquent and migrations)
- Laravel migrations are the single source of truth for the schema
- Holds WHO reference tables (LMS values) as seeded, versioned data

### Notifications: Firebase Cloud Messaging
- Laravel sends pushes to FCM using a service account
- Device tokens are stored per user and device in PostgreSQL
- Reminders are scheduled by Laravel. FCM only delivers them.

### Meal recommendations: Python microservice
- **Language:** Python 3 with FastAPI
- **Called by:** Laravel only (internal, not exposed to the mobile app)
- **Safety rule:** meal safety filtering (by age and allergies) is done in **Laravel**, before the service is called. The Python service only ranks the safe meals Laravel sends it, and never adds meals.
- **Input:** child age (months), the safe meals filtered by Laravel, and the child's previous food ratings
- **Output:** the same safe meals as a ranked list of meal IDs
- **Ranking:** content-based filtering with cosine similarity, built from the child's previous food ratings. This is a core part of the project from the start.

## Cross-cutting Standards

| Concern | Standard |
|---|---|
| Security | HTTPS everywhere; secrets in environment variables, never in git; encryption at rest via Supabase |
| Privacy | Minimal data collection; parent-initiated account deletion |
| Testing | Laravel: Pest feature tests; Flutter: unit + widget tests; Python: pytest |
| Medical data correctness | WHO calculations, schedule generation and delay rescheduling covered by tests against published reference values |
| Disclaimer | Health screens state that the app is a supporting information tool and does not replace consulting a doctor |
| API contract | Documented (OpenAPI) and versioned |
| Time zones | Store UTC; schedule reminders in the parent's local time zone |
| Source control | Git, small PRs aligned with roadmap phases |
| Dev environment | Laravel and the Python service run in Docker Compose; Flutter is pinned with FVM (`.fvmrc`); library versions are locked by committed lockfiles; LF line endings enforced by `.gitattributes` (team uses macOS and Windows) |
