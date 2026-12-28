# Plan: Phase 0.1 Repo & Project Skeletons

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

## 1. Shared environment (prepared before the developers start)

Owner: advisor (done)

1.1 [x] Add `.gitattributes` (LF line endings for text files; mark binaries and lockfiles) and `.editorconfig`.
1.2 [x] Add a root `.gitignore` for OS and editor files, `.env` files and `.fvm/`.
1.3 [x] Add `.fvmrc` pinning Flutter 3.47.9.
1.4 [x] Add `docker/backend/Dockerfile`: `php:8.4-cli` with `pdo_pgsql`, `pgsql`, `intl`, `zip`, `bcmath`, `pcntl`, Composer from `composer:2`, Node from `node:24`, running as a non-root user.
1.5 [x] Add `docker/recommender/entrypoint.sh`: keeps a virtualenv in a Docker volume in sync with `requirements.txt` on every start.
1.6 [x] Add `compose.yaml` with services `backend` (port 8000), `recommender` (port 8001, `uvicorn app.main:app --reload`) and `vite` (port 5173, profile `assets`, for Stage 1.6).
1.7 [x] Add shared VS Code settings (`.vscode/extensions.json`, `.vscode/settings.json` pointing the Flutter SDK at FVM).
1.8 [x] Add the development setup section to the root `README.md`.

The Dockerfiles live in `docker/`, not in the project folders, so `backend/` is still empty when `composer create-project` runs.

## 2. Developer tools (each developer, on their own machine)

Owner: Both

2.1 [x] Follow the README prerequisites: Docker Desktop, FVM, and Xcode (macOS) or Android Studio (Windows).
2.2 [x] Run `docker compose build`, and check `docker compose version` and `fvm --version`.
2.3 [x] Run `fvm install` in the repo, and check that `fvm flutter --version` reports 3.47.9.

## 3. Laravel app (`backend/`)

Owner: Both

3.1 [x] Create a Laravel 12.x project: `docker compose run --rm backend composer create-project laravel/laravel:^12.0 .`
3.2 [x] Confirm `backend/.env` is gitignored, and `backend/.env.example`, `composer.lock` and `package-lock.json` are committed.
3.3 [x] Replace PHPUnit with Pest and convert the default example tests to Pest.
3.4 [x] Run the tests (`docker compose run --rm backend php artisan test`). They must pass.
3.5 [x] Run `docker compose up backend` and check that the welcome page loads on `http://localhost:8000`.

## 4. Python service (`recommender/`)

Owner: Both

4.1 [x] Add `recommender/requirements.txt` with exact (`==`) versions of FastAPI, uvicorn and pytest.
4.2 [x] Add a minimal FastAPI app at `recommender/app/main.py` (the module path `compose.yaml` runs).
4.3 [x] Add `recommender/.env.example`.
4.4 [x] Add one sample pytest test and make sure it passes (`docker compose run --rm recommender pytest`).
4.5 [x] Run `docker compose up recommender` and check that `http://localhost:8001/docs` loads.

## 5. Flutter app (`mobile/`)

Owner: Both

5.1 [x] Create a Flutter project in `mobile/` with `fvm flutter create`, platforms iOS and Android.
5.2 [x] Commit `pubspec.lock`.
5.3 [x] Add `mobile/.env.example`, and gitignore `mobile/.env`.
5.4 [x] Make sure the default widget test passes with `fvm flutter test`.
5.5 Run the app with `fvm flutter run`: on an iOS simulator (macOS) and on an Android emulator (Windows). iOS simulator: done (macOS). Android emulator: still to check on Windows.

## 6. Docs & wrap-up

Owner: Both

6.1 [x] Check the root `README.md` setup steps against what was built, and fix anything that differs.
6.2 [x] Check that no `.env` file or other secret is tracked by git.
6.3 [x] Fill in the pinned Versions table in requirements.md.
6.4 Go through [validation.md](validation.md) and tick every item. The Windows items are checked by the Windows developer on their machine.

Changes made during implementation (6.1):

- `backend/.env.example` stores sessions and cache in files (`SESSION_DRIVER=file`, `CACHE_STORE=file`), not in the database. Laravel's default needs a local SQLite file that isn't in git, so the welcome page failed on a fresh clone. Phase 0.2 switches them when it connects the database.
- `.fvmrc` sets `"updateVscodeSettings": false` and has no final newline, and `.editorconfig` keeps it that way. Otherwise `fvm install` (FVM 4.4.1) rewrites `.fvmrc` and `.vscode/settings.json` and leaves `git status` dirty.
