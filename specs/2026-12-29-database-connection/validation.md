# Validation: Phase 0.2 Database connection

The phase can be merged when every item below is true on a fresh clone of the `feature/0.2-database-connection` branch, with the shared database details filled in in `backend/.env`. Items marked **(both)** are checked on macOS and on Windows.

## Connection

- [x] **(both)** `docker compose run --rm backend php artisan db:show` connects, and shows PostgreSQL and the Session pooler host.
- [x] `DB_SSLMODE=require` is set in `backend/.env.example`, and `require` is the default for `pgsql` in `backend/config/database.php`.
- [x] The Data API is shown as off in the Supabase dashboard.

## First migration

- [x] **(both)** `docker compose run --rm backend php artisan migrate:status` shows all three migrations as `Ran`, and none as `Pending`.
- [x] The `public` schema has exactly these tables: `users`, `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs` and `migrations`.
- [x] **(both)** With `docker compose up backend` running, `http://localhost:8000` loads the welcome page, and a new row appears in `sessions`.

## Tests

- [x] **(both)** `docker compose run --rm backend php artisan test` passes, including `DatabaseTest`.
- [x] The tests don't need the shared database: `docker compose run --rm -e DB_HOST=127.0.0.1 backend php artisan test` also passes.
- [x] `docker compose run --rm backend ./vendor/bin/pint --test` reports no style issues.

## Guards for the shared database

Keep `-e DB_HOST=127.0.0.1` in these two commands. It points Laravel away from the shared database, so nothing is lost if a guard doesn't work.

- [x] `docker compose run --rm -e DB_HOST=127.0.0.1 -e DB_CONNECTION=pgsql -e DB_DATABASE=postgres backend php artisan test` fails with the `TestCase` guard's error, not with a connection error.
- [x] `docker compose run --rm -e DB_HOST=127.0.0.1 backend php artisan migrate:fresh` is refused as a prohibited command, not with a connection error.

## Secrets and docs

- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing.
- [x] `DB_HOST`, `DB_USERNAME` and `DB_PASSWORD` are empty in `backend/.env.example`, and the branch's diff and the PR contain no real connection details.
- [x] Following only the README and the privately shared details, Tasneem can connect from macOS.
