# Validation: Phase 0.1 Repo & Project Skeletons

The phase can be merged when every item below is true on a fresh clone of the `feature/0.1-project-skeletons` branch.

## Each app runs locally

- [ ] **Laravel:** `php artisan serve` (on PHP 8.3+) serves the Laravel welcome page.
- [ ] **Flutter:** `flutter run` launches the app on an **iOS simulator**. Android is not required in this phase.
- [ ] **Python:** `uvicorn` starts the FastAPI service (Python 3.11 venv), and `/docs` loads in the browser.

## Default tests pass

- [ ] **Laravel:** Pest tests pass (`php artisan test` or `./vendor/bin/pest`).
- [ ] **Flutter:** `flutter test` passes.
- [ ] **Python:** `pytest` passes.

## README run steps

- [ ] The root `README.md` lists the prerequisites and the install, run and test steps for `backend/`, `mobile/` and `recommender/`.
- [ ] A teammate can follow the README from a fresh clone and get all three projects running without extra help.

## No secrets committed

- [ ] Each project has a committed `.env.example`.
- [ ] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.
- [ ] Virtualenv, `vendor/` and other generated folders are gitignored.

## Spec housekeeping

- [ ] The Versions table in [requirements.md](requirements.md) shows the exact installed versions.
