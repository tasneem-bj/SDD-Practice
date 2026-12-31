# Validation: Phase 1.1 Parent registration & login (API) with Sanctum

The phase can be merged when every item below is true on a fresh clone of the `feature/1.1-parent-auth-api` branch. Items marked **(both)** are checked on macOS and on Windows.

## Tests and lint

- [x] **(both)** `docker compose run --rm backend php artisan test` passes, including `RegisterTest`, `LoginTest` and `LogoutTest`. *macOS: passed 2026-12-31. Windows: passed, reported by Tasneem 2026-12-31.*
- [x] `docker compose run --rm backend ./vendor/bin/pint --test` reports no issues. *Passed 2026-12-31.*
- [x] The pull request's three checks, `backend`, `mobile` and `recommender`, pass. *Passed 2026-12-31 (#19).*

## Database

- [x] `docker compose run --rm backend php artisan migrate:status` shows `create_personal_access_tokens_table` as `Ran`, and nothing pending. *Passed 2026-12-31.*

## Endpoints

Start the backend with `docker compose up backend`. Run the commands in one terminal (Git Bash on Windows). The database is shared, so use a made-up address: `tasneem-test@example.com` or `montaha-test@example.com`, with a test password you use nowhere else.

```sh
API=http://localhost:8000/api/v1
EMAIL=tasneem-test@example.com
DEVICE=11111111-1111-4111-8111-111111111111   # Montaha: use 2s instead of 1s in the first group

# Register
curl -i $API/register -H 'Content-Type: application/json' \
  -d "{\"name\":\"Test Parent\",\"email\":\"$EMAIL\",\"password\":\"test-password\"}"

# Log in
curl -i $API/login -H 'Content-Type: application/json' \
  -d "{\"email\":\"$EMAIL\",\"password\":\"test-password\",\"device_id\":\"$DEVICE\"}"

# Log out, with the token from the log-in answer
curl -i -X POST $API/logout -H 'Authorization: Bearer <token>'
```

- [x] **(both)** Register returns `201` with `id`, `name` and `email`, and no token or password. *macOS: passed 2026-12-31. Windows: passed, reported by Tasneem 2026-12-31.*
- [x] Registering the same email again, in capitals, returns `422` with an Arabic message under `errors.email`. *Passed 2026-12-31.*
- [x] Registering with a password of 37 Arabic letters returns `422`, and `errors.password` says "كلمة المرور طويلة جدًا. الحد الأقصى 72 حرفًا إنجليزيًا أو 36 حرفًا عربيًا." (`curl` shows Arabic as `\u…` codes; add `| docker compose run --rm -T backend php -r 'echo json_encode(json_decode(stream_get_contents(STDIN)), JSON_UNESCAPED_UNICODE);'` and use `-s` instead of `-i` to read it.) *Passed 2026-12-31.*
- [x] **(both)** Log-in returns `200` with a `token` and the account. *macOS: passed 2026-12-31. Windows: passed, reported by Tasneem 2026-12-31.*
- [x] Log-in with a wrong password, and with an email that has no account, both return `401` with the same body, `invalid_credentials`. *Passed 2026-12-31.*
- [x] After a second log-in with the same `device_id`, the first token returns `401` on log-out, and the second returns `204`. *Passed 2026-12-31.*
- [x] **(both)** Using a token again after log-out returns `401` with `unauthenticated`, as JSON. *macOS: passed 2026-12-31. Windows: passed, reported by Tasneem 2026-12-31.*
- [x] After 5 wrong passwords in a minute, the 6th attempt returns `429` with `too_many_attempts` and the seconds left. After that time, the right password works. *Passed 2026-12-31.*
- [x] `curl -i http://localhost:8000/api/v1/health` still returns `200` with `{"status":"ok","database":"ok"}`. *Passed 2026-12-31.*

## Account status

- [x] `LoginController` calls `ensureCanLogIn` after the password check and before it creates a token. *Passed 2026-12-31.*

## Secrets and privacy

- [x] In the shared database, `users.password` holds a hash, and `personal_access_tokens.token` differs from the token that log-in returned. *Passed 2026-12-31.*
- [x] After these checks, `backend/storage/logs/laravel.log` contains no test password and no token. *Passed 2026-12-31.*
- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing. *Passed 2026-12-31.*
- [x] No token or real email address appears in the changes: read `git diff main...HEAD`. *Passed 2026-12-31.*

## Docs

- [x] `backend/openapi.yaml` describes the three endpoints with the statuses in requirements.md, and opens without errors in an OpenAPI viewer such as the Swagger Editor. *The Redocly validator reports it valid, 2026-12-31. Opened in the Swagger Editor without errors, reported by Tasneem 2026-12-31.*
- [x] The README has the *API log-in* section described in plan.md, 5.2. *Passed 2026-12-31.*
