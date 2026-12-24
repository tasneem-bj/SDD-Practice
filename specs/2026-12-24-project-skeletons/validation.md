# Validation: Phase 0.1 Repo & Project Skeletons

The phase can be merged when every item below is true on a fresh clone of the `feature/0.1-project-skeletons` branch, on **both** developers' machines (macOS and Windows) unless the item says otherwise.

## Shared environment

- [ ] With only Docker Desktop, FVM and the platform SDK (Xcode or Android Studio) installed, the README steps get every project running. No local PHP, Composer, Python or Node install is needed.
- [ ] `docker compose build` succeeds.
- [ ] `fvm flutter --version` reports the version in `.fvmrc`.
- [ ] After a fresh clone on Windows, `git status` is clean (no line-ending changes).

## Each app runs locally

- [ ] **Laravel:** `docker compose up backend` serves the Laravel welcome page on `http://localhost:8000`, and `php -v` in the container reports 8.4.
- [ ] **Python:** `docker compose up recommender` starts the FastAPI service, and `http://localhost:8001/docs` loads.
- [ ] **Flutter (macOS):** `fvm flutter run` launches the app on an **iOS simulator**.
- [ ] **Flutter (Windows):** `fvm flutter run` launches the app on an **Android emulator**.

## Default tests pass

- [ ] **Laravel:** `docker compose run --rm backend php artisan test` passes (Pest).
- [ ] **Python:** `docker compose run --rm recommender pytest` passes.
- [ ] **Flutter:** `fvm flutter test` passes.

## Lockfiles and secrets

- [ ] `composer.lock`, `package-lock.json` and `pubspec.lock` are committed, and `requirements.txt` pins exact versions.
- [ ] Each project has a committed `.env.example`.
- [ ] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.
- [ ] `vendor/`, `node_modules/`, `.fvm/`, Python caches and other generated folders are gitignored.

## Spec housekeeping

- [ ] The pinned Versions table in [requirements.md](requirements.md) shows the exact versions.
