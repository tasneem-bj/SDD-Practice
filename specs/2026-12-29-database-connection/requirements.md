# Requirements: Phase 0.2 Database connection

## Context

Second phase of **Stage 0: Foundation** in [roadmap.md](../roadmap.md).

> **Outcome:** Laravel connected to the shared Supabase dev database; first migration runs; Pest tests run on in-memory SQLite.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Laravel | The only client of the database. Its migrations are the single source of truth for the schema |
| PostgreSQL (Supabase) | One shared dev project, used by both developers. Used as a database only |
| SQLite (in memory) | The database for automated tests, created fresh for each run |

Mission principle: **Privacy of child data.** No child data is stored yet, but the connection is encrypted and closed to other clients from the start.

Branch: `feature/0.2-database-connection`

## Scope

### In scope

- Laravel connects to the shared Supabase dev database through the **Session pooler**, over SSL.
- `backend/.env.example` lists the database settings, without real values.
- The first migration creates these tables:

  | Migration | Tables |
  |---|---|
  | `0001_01_01_000000_create_users_table` | `users`, `sessions` |
  | `0001_01_01_000001_create_cache_table` | `cache`, `cache_locks` |
  | `0001_01_01_000002_create_jobs_table` | `jobs`, `job_batches`, `failed_jobs` |

- Sessions and cache move from files to the database.
- The Supabase Data API is turned off.
- Pest feature tests run the migrations on in-memory SQLite.
- Two guards protect the shared database: tests refuse to run on anything but in-memory SQLite, and destructive artisan commands are blocked.
- The README explains how to connect to the database.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| `GET /api/v1/health` endpoint and Flutter call | 0.3 |
| CI (tests and lint run automatically) | 0.4 |
| Sanctum and its `personal_access_tokens` table | 1.1 |
| `verification_codes` table | 1.3 |
| Password reset | 1.4 |
| User roles and account status columns | 1.7, 1.8 |
| Children and health data tables | Stage 2 and later |
| Production Supabase project | Stage 7 |

## Decisions

1. **Owner:** the first migration must be run once, by one person. Decision: **Montaha implements this phase and runs the migration; Tasneem checks it from macOS.** The Supabase dev project already exists, and Montaha has access to it.
2. **Connection:** the direct connection to Supabase may need IPv6, which Docker Desktop often lacks. Decision: **use the Session pooler, port 5432.** Its username has the form `postgres.<project-ref>`.
3. **SSL:** Laravel's default (`sslmode=prefer`) silently falls back to an unencrypted connection. Decision: **`require`**, both in `.env.example` and as the default in `config/database.php`, so a missing setting can't turn encryption off.
4. **First tables:** Laravel's default migrations include `password_reset_tokens`, but our password reset uses 6-digit codes in `verification_codes` (see tech-stack.md). Decision: **remove `password_reset_tokens` before the first migration, and keep the other default tables.** Migrations on the shared database only add, so an unused table is easiest to leave out now.
5. **Sessions and cache:** phase 0.1 kept them in files because there was no database. Decision: **move both to the database** (`SESSION_DRIVER=database`, `CACHE_STORE=database`). From this phase on, the Laravel pages need a working database connection.
6. **Supabase Data API:** Supabase can serve the tables in the `public` schema through its own API, without going through Laravel. Decision: **turn the Data API off.** Nothing in our design uses it, and Laravel's connection doesn't depend on it.
7. **Protecting the shared database in tests:** `RefreshDatabase` rebuilds the database it is connected to. `phpunit.xml` points it at in-memory SQLite, but a cached Laravel config or a real environment variable overrides that. Decision: **the base `TestCase` stops with a clear error unless the connection is in-memory SQLite.**
8. **Destructive commands:** tech-stack.md forbids `migrate:fresh`, `migrate:reset`, `migrate:rollback` and `db:wipe` on the shared database. Decision: **block them in code with `DB::prohibitDestructiveCommands()`, except while tests run.** This also blocks `migrate:refresh`. A rule in a document doesn't stop a mistyped command.
9. **Credentials:** the connection details are shared **privately**, never through git, a PR, an issue or an AI chat. They live only in each developer's `backend/.env`.
