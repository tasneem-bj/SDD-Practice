# Plan: Phase 0.1 Repo & Project Skeletons

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

## 1. PHP upgrade

1.1 Show the user the exact command to install PHP 8.3+ (e.g. Homebrew `php`) and get approval before running it.
1.2 Install PHP 8.3+.
1.3 Make sure the new PHP comes before XAMPP's PHP 8.2.4 on `PATH`, and that `composer -V` reports the new PHP.
1.4 Record the installed PHP version in requirements.md.

## 2. Laravel app (`backend/`)

2.1 Create a Laravel 13.x project in `backend/` with Composer.
2.2 Confirm `backend/.env` is gitignored and `backend/.env.example` is committed.
2.3 Replace PHPUnit with Pest and convert the default example tests to Pest.
2.4 Run the tests (`php artisan test` or `./vendor/bin/pest`). They must pass.
2.5 Run `php artisan serve` and check that the welcome page loads.

## 3. Flutter app (`mobile/`)

3.1 Create a Flutter project in `mobile/` with platforms iOS and Android.
3.2 Add `mobile/.env.example`, and gitignore `mobile/.env`.
3.3 Make sure the default widget test passes with `flutter test`.
3.4 Run the app on an iOS simulator with `flutter run`.

## 4. Python service (`recommender/`)

4.1 Create a virtualenv with `/opt/homebrew/bin/python3.11`, and gitignore it.
4.2 Add a pinned dependency file with FastAPI, uvicorn and pytest.
4.3 Add a minimal FastAPI app.
4.4 Add `recommender/.env.example`, and gitignore `recommender/.env`.
4.5 Add one sample pytest test and make sure it passes.
4.6 Run the app with `uvicorn` and check that `/docs` loads.

## 5. Docs & wrap-up

5.1 Update the root `README.md` with prerequisites (PHP 8.3+, Composer, Flutter, Python 3.11, Node) and install, run and test steps for each project.
5.2 Check that no `.env` file or other secret is tracked by git.
5.3 Update the Versions table in requirements.md with the exact installed versions.
5.4 Go through [validation.md](validation.md) and tick every item.
