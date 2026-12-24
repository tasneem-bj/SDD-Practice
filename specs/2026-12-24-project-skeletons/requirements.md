# Requirements: Phase 0.1 Repo & Project Skeletons

## Context

First phase of **Stage 0: Foundation** in [roadmap.md](../roadmap.md).

> **Outcome:** Laravel app, Flutter app and Python service scaffolded; each runs locally.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role |
|---|---|
| Laravel | REST API (`/api/v1/...`) + admin web dashboard |
| Flutter | Parent mobile app (iOS & Android) |
| Python (FastAPI) | Internal meal-recommendation service, called by Laravel only |

Branch: `feature/0.1-project-skeletons`

## Scope

### In scope

- Scaffold three projects in one repo (monorepo), each in a top-level folder:

  | Folder | Project |
  |---|---|
  | `backend/` | Laravel app |
  | `mobile/` | Flutter app (targets: iOS and Android) |
  | `recommender/` | Python FastAPI service |

  `specs/` stays where it is.
- Each project gets a **`.env.example`** file. Real `.env` files are gitignored, so no secrets go into git.
- Each project has its **test runner wired up**, with at least one passing sample test:
  - Laravel: **Pest**, replacing the default PHPUnit example tests
  - Flutter: `flutter_test`
  - Python: `pytest`
- Upgrade PHP to **8.4**, because Laravel 13.x requires 8.3 or later (see Decisions).
- Root `README.md` documents how to install and run each project.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Supabase PostgreSQL connection and first migration | 0.2 |
| `GET /api/v1/health` endpoint and Flutter call | 0.3 |
| CI (tests and lint run automatically) | 0.4 |
| Arabic & RTL setup | 0.5 |
| Tailwind / admin dashboard | 1.6 and later |
| Fixing the Android toolchain and running on Android | Follow-up outside this phase; must be done before Stage 3 (notifications) |

## Decisions

1. **Layout:** monorepo with top-level folders `backend/`, `mobile/`, `recommender/`.
2. **Extras beyond the framework scaffold:** `.env.example` files and test runners only.
3. **Versions:** use what is installed if the latest Laravel and FastAPI support it, and upgrade only where needed.
4. **PHP upgrade:** installed PHP 8.2.4 (XAMPP) is below Laravel 13.x's `php ^8.3`. Decision: **upgrade PHP to 8.4 (Homebrew `php@8.4`) and use Laravel 13.x**. Laravel's official support table lists PHP 8.3–8.5 for Laravel 13, so Homebrew's default PHP (8.6.1) is outside it. PHP 8.4 is also supported by Laravel 11 and 12, which the user's other projects use. The install command must be shown to the user and approved before it runs.
5. **Python:** system `python3` is 3.9.6, below FastAPI 0.168.4's `>=3.11`. Decision: **use the Homebrew Python 3.11.15 already installed** (`/opt/homebrew/bin/python3.11`) for the service's virtualenv. No upgrade.
6. **Android:** `flutter doctor` reports missing Android cmdline-tools and unaccepted licenses. Decision: **validate on iOS only** in this phase. The Android toolchain fix is a follow-up that must be done before Stage 3 (notifications).
7. **Laravel tests:** **Pest** (as set in the tech stack).

## Versions

Installed versions found on the development machine on 2026-12-24:

| Tool | Installed | Required by latest | Action |
|---|---|---|---|
| PHP | 8.2.4 (XAMPP); now 8.4.29 (Homebrew `php@8.4`) | Laravel 13.x: `^8.3` | **Upgraded to 8.4.29** |
| Composer | 2.10.3 | — | Use as is |
| Laravel | — | latest `laravel/laravel` v13.11.0 | Install 13.x |
| Flutter | 3.47.1 (stable) | — | Use as is |
| Dart | 3.13.1 | — | Use as is |
| Python | 3.9.6 (system), 3.11.15 (Homebrew) | FastAPI 0.168.4: `>=3.11` | Use 3.11.15 |
| FastAPI | — | latest 0.168.4 | Install latest |
| Node / npm | 24.22.0 / 11.19.1 | — | Use as is (Laravel's default Vite setup) |
| Xcode | 27.3 | — | Use as is |

After implementation, update this table with the exact installed versions: the new PHP, Laravel framework, Pest, FastAPI, uvicorn and pytest.
