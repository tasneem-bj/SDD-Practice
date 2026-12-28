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
- **Shared, pinned dev environment** for 2 developers (one on macOS, one on Windows), so both run the same tool versions without installing them by hand:
  - `backend/` and `recommender/` run in **Docker Compose** (`compose.yaml` at the root, Dockerfiles in `docker/`). PHP, Composer, Node and Python come from the Docker images, not from the developer's machine.
  - `mobile/` runs natively, and its Flutter version is pinned with **FVM** (`.fvmrc` at the root).
  - Package versions are locked by committed lockfiles: `composer.lock`, `package-lock.json`, `pubspec.lock` and a pinned `recommender/requirements.txt`.
  - `.gitattributes` forces LF line endings, so files edited on Windows don't break shell scripts in the containers or show as fully changed in diffs. `.editorconfig` sets shared editor settings.
- Each project gets a **`.env.example`** file. Real `.env` files are gitignored, so no secrets go into git.
- Each project has its **test runner wired up**, with at least one passing sample test:
  - Laravel: **Pest**, replacing the default PHPUnit example tests
  - Flutter: `flutter_test`
  - Python: `pytest`
- Use **Laravel 12** with PHP **8.4** (in the backend Docker image). Laravel 12 supports PHP 8.2 to 8.5 (see Decisions).
- Root `README.md` documents how to install and run each project on macOS and Windows.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Connection to the shared Supabase dev database, and first migration (tests use in-memory SQLite) | 0.2 |
| `GET /api/v1/health` endpoint and Flutter call | 0.3 |
| CI (tests and lint run automatically) | 0.4 |
| Arabic & RTL setup | 0.5 |
| Tailwind / admin dashboard | 1.6 and later |
| Parent registration & login with Laravel Sanctum | 1.1 |

## Decisions

1. **Layout:** monorepo with top-level folders `backend/`, `mobile/`, `recommender/`.
2. **Extras beyond the framework scaffold:** the shared dev environment (Docker Compose, FVM, lockfiles, `.gitattributes`, `.editorconfig`), `.env.example` files and test runners only.
3. **Dev environment: Docker + FVM.** The team uses macOS and Windows, and installing the same PHP and Python versions natively on both is hard. Decision: **run `backend/` and `recommender/` in Docker Compose, and pin Flutter with FVM.** Flutter stays native because the iOS simulator and the Android emulator cannot run inside Docker. Each developer installs only Docker Desktop, FVM and an IDE. Windows uses Docker Desktop with the WSL 2 backend. This replaces the earlier plan to install PHP 8.4 with Homebrew.
4. **Laravel and PHP:** Decision: **Laravel 12** (`laravel/laravel:^12.0`) instead of Laravel 13. Laravel 12 requires `php ^8.2`, and Laravel's support table lists PHP 8.2–8.5 for it. Decision: **PHP 8.4, from the official `php:8.4` Docker image**, unchanged. PHP 8.4 is also supported by Laravel 11. No PHP needs to be installed on the developer's machine, and the Docker setup does not change.
5. **Python:** FastAPI 0.168.4 requires `>=3.11`. Decision: **Python 3.11, from the official `python:3.11-slim` Docker image.** Dependencies are pinned with exact versions in `requirements.txt`.
6. **Android:** the Windows developer cannot run the iOS simulator, so Android is their only target. Decision: **validate Flutter on iOS (macOS) and on the Android emulator (Windows) in this phase.** Each developer fixes their own `flutter doctor` issues for their target.
7. **Laravel tests:** **Pest** (as set in the tech stack).
8. **Pinning precision:** Docker images are pinned to a minor version (`php:8.4`, `python:3.11`, `node:24`), so patch updates still arrive. Flutter is pinned to an exact version in `.fvmrc`. Library versions are exact, through the lockfiles. Upgrading any pin is done in its own small PR, so both developers switch at the same time.

## Versions

Installed versions found on the development machine on 2026-12-24:

| Tool | Installed | Required by latest | Action |
|---|---|---|---|
| PHP | 8.2.4 (XAMPP); now 8.4.29 (Homebrew `php@8.4`) | Laravel 12.x: `^8.2` | **Upgraded to 8.4.29** |
| Composer | 2.10.3 | — | Use as is |
| Laravel | — | latest Laravel 12: `laravel/laravel` v12.12.2 | Install 12.x |
| Flutter | 3.47.1 (stable) | — | Use as is |
| Dart | 3.13.1 | — | Use as is |
| Python | 3.9.6 (system), 3.11.15 (Homebrew) | FastAPI 0.168.4: `>=3.11` | Use 3.11.15 |
| FastAPI | — | latest 0.168.4 | Install latest |
| Node / npm | 24.22.0 / 11.19.1 | — | Use as is (Laravel's default Vite setup) |
| Xcode | 27.3 | — | Use as is |

With Docker + FVM (Decision 3), the table above is history: the pinned versions below are what the team uses, whatever is installed on each machine.

| Tool | Pinned in | Version |
|---|---|---|
| PHP | `docker/backend/Dockerfile` (`php:8.4-cli` image) | 8.4.x (8.4.29 on 2026-12-29) |
| Composer | `docker/backend/Dockerfile` (`composer:2` image) | 2.x (2.11.4 on 2026-12-29) |
| Node / npm | `docker/backend/Dockerfile` (`node:24` image) | 24.x (Node 24.24.0, npm 11.21.3 on 2026-12-29) |
| Python | `compose.yaml` (`python:3.11-slim` image) | 3.11.x (3.11.18 on 2026-12-29) |
| Flutter | `.fvmrc` | 3.47.9 (stable) |
| Laravel (12.x), Pest | `backend/composer.lock` | `laravel/framework` 12.78.0, `pestphp/pest` 4.7.8 (with `phpunit/phpunit` 12.5.33) |
| FastAPI, uvicorn, pytest | `recommender/requirements.txt` | FastAPI 0.170.1, uvicorn 0.58.0, pytest 9.2.0 |

Docker images are pinned to a minor version (Decision 8), so the patch versions in brackets are what the images contained when this phase was built. FastAPI 0.170.1 replaced 0.168.4 as the latest release before implementation; it also requires Python `>=3.11`.
