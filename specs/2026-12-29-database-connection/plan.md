# Plan: Phase 0.2 Database connection

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

Groups 1 and 2 don't depend on each other. Group 3 needs both, because the migrations must be final before they run on the shared database. Group 4 comes last.

## 1. Supabase project and connection

Owner: Montaha

1.1 [x] In the Supabase dashboard, check that the dev project is running and that its `public` schema has no tables. If it has some, stop and agree with Tasneem what to do with them.
1.2 [x] Turn the **Data API** off in the project's settings.
1.3 [x] Copy the **Session pooler** connection details, and share them with Tasneem privately.
1.4 [x] In `backend/.env.example`, set `DB_CONNECTION=pgsql`, `DB_PORT=5432`, `DB_DATABASE=postgres` and `DB_SSLMODE=require`. Leave `DB_HOST`, `DB_USERNAME` and `DB_PASSWORD` empty, with a comment pointing to the README.
1.5 [x] In `backend/.env.example`, set `SESSION_DRIVER=database` and `CACHE_STORE=database`, and remove the comment about phase 0.2.
1.6 [x] In `backend/config/database.php`, change the default `sslmode` of the `pgsql` connection from `prefer` to `require`.
1.7 [x] If `backend/` isn't set up yet, follow *First-time setup in the repo* in the README. Then fill in the real values in `backend/.env`.

## 2. Migrations, tests and guards

Owner: Montaha

2.1 [x] Remove `password_reset_tokens` from `0001_01_01_000000_create_users_table.php`, in both `up()` and `down()`.
2.2 [x] In `backend/tests/TestCase.php`, stop with a clear error before any test touches the database, unless the default connection is `sqlite` with the database `:memory:`.
2.3 [x] In `backend/tests/Pest.php`, turn on `RefreshDatabase` for the `Feature` tests.
2.4 [x] Add `backend/tests/Feature/DatabaseTest.php`. It checks that:
  - the tests run on in-memory SQLite
  - the tables listed in requirements.md exist, and `password_reset_tokens` doesn't
  - a user made with the factory can be saved and read back
2.5 [x] In `AppServiceProvider::boot()`, call `DB::prohibitDestructiveCommands()`, except while tests run on in-memory SQLite. Checking the environment name alone would let `--env=testing` get around the guard.
2.6 [x] Run the tests: `docker compose run --rm backend php artisan test`. They must pass.
2.7 [x] Check the code style: `docker compose run --rm backend ./vendor/bin/pint --test`.

## 3. First migration on the shared database

Owner: Montaha

3.1 [x] Check the connection: `docker compose run --rm backend php artisan db:show`. It must show PostgreSQL and the Session pooler host.
3.2 [x] Run `docker compose run --rm backend php artisan migrate:status`. It must report that the migration table doesn't exist yet.
3.3 [x] Tell Tasneem, then run `docker compose run --rm backend php artisan migrate`. From here on, these three migration files must not be edited. Any change is a new migration.
3.4 [x] Run `migrate:status` again. All three migrations must show `Ran`.
3.5 [x] Run `docker compose up backend`, open `http://localhost:8000`, and check that a row appears in the `sessions` table.

## 4. Docs and wrap-up

Owner: Montaha (4.1, 4.2, 4.4), Tasneem (4.3)

4.1 [x] Update the root `README.md`: replace the note about files and phase 0.2, list the `DB_*` values to fill in and where to find them, and mention the two guards.
4.2 [x] Check that no credentials are tracked by git.
4.3 [x] On macOS, connect with the shared details and run `migrate:status` and the tests. Don't run `migrate`.
4.4 [x] Go through [validation.md](validation.md) and tick every item.
