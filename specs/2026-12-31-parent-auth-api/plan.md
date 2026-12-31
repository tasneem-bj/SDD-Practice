# Plan: Phase 1.1 Parent registration & login (API) with Sanctum

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

The groups are done in order: 2 and 3 need the setup in group 1.

## 1. Sanctum and API errors

Owner: Tasneem

1.1 [x] Install Sanctum: `docker compose run --rm backend composer require laravel/sanctum`. Commit `composer.json` and `composer.lock` together.
1.2 [x] Publish its config and migration: `docker compose run --rm backend php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"`. In `backend/config/sanctum.php`, set `'guard' => []` and keep `'expiration' => null`.
1.3 [x] In `backend/app/Models/User.php`, add the `HasApiTokens` trait and save `email` in lowercase.
1.4 [x] In `backend/bootstrap/app.php`, for requests under `api/*`:
  - always render errors as JSON (`shouldRenderJsonWhen`)
  - don't redirect guests (`redirectGuestsTo` returns `null`)
  - answer an `AuthenticationException` with `401` and the `unauthenticated` body
1.5 [x] Update the Arabic texts: in `backend/lang/ar/auth.php`, the new `failed` and `throttle` wording and an `unauthenticated` text; in `backend/lang/ar/validation.php`, the names of `name`, `email`, `password` and `device_id` under `attributes`, and the message for a password that is too long (Decision 6). Add `backend/lang/ar.json` with Laravel's "(and :count more errors)", which it adds to `message` when several fields fail.

## 2. Register

Owner: Tasneem

2.1 [x] Add `backend/app/Http/Resources/UserResource.php`, which returns only `id`, `name` and `email`.
2.2 [x] Add `backend/app/Http/Requests/RegisterRequest.php` with the field rules. It converts the email to lowercase before validation, and checks it with `email:rfc,filter`. The password's maximum is checked in bytes with `strlen`, not with Laravel's `max` rule, which counts characters.
2.3 [x] Add `backend/app/Http/Controllers/Auth/RegisterController.php` and the route `POST /register`, limited to 10 requests per minute for each IP address. The limit answers with the `too_many_attempts` body.
2.4 [x] Add `backend/tests/Feature/Auth/RegisterTest.php`. It checks that:
  - a valid request returns `201` with exactly `id`, `name` and `email`, no token, and creates no token
  - the password is saved hashed, and the email in lowercase
  - each missing or invalid field returns `422` with an Arabic message, including `mona@mail` and a 7-character password
  - a password of 72 English letters or 36 Arabic letters (both 72 bytes) is accepted
  - a password of 73 English letters or 37 Arabic letters returns `422` with the message in Decision 6
  - an email already used is refused, also with different capitals
  - the 11th request in a minute returns `429`

## 3. Log-in and log-out

Owner: Tasneem

3.1 [x] Add `backend/app/Http/Requests/LoginRequest.php` with the field rules and the lowercase email.
3.2 [x] Add `backend/app/Http/Controllers/Auth/LoginController.php` and the route `POST /login`. In this order:
  1. refuse with `429` after 5 failed attempts for this email and IP address
  2. check the password, computing a hash even when the email is unknown; if it fails, count the attempt and answer `401`
  3. call `ensureCanLogIn($user)`, empty for now, with a comment pointing to 1.3 and 1.8
  4. clear the failed attempts
  5. in one transaction, delete the tokens named `device_id` and create the new one
3.3 [x] Add `backend/app/Http/Controllers/Auth/LogoutController.php` and the route `POST /logout` behind `auth:sanctum`. It deletes only the token used in the request.
3.4 [x] Add `backend/tests/Feature/Auth/LoginTest.php`. It checks that:
  - a valid log-in returns `200` with a token and the account, and the token works on `/logout`
  - capitals in the email don't matter
  - a wrong password and an unknown email return the same `401` body
  - a missing or invalid `device_id` returns `422`
  - a second log-in with the same `device_id` ends the first token, also when another account logs in
  - log-ins with two different `device_id` values keep both tokens
  - the 6th attempt after 5 failures returns `429`, works again after a minute, and a successful log-in clears the count
  - an unverified account can log in (1.3 changes this test)
3.5 [x] Add `backend/tests/Feature/Auth/LogoutTest.php`. It checks that:
  - log-out returns `204`, and the same token then returns `401`
  - the parent's other devices stay logged in
  - a request with no token returns `401` with the `unauthenticated` body, also without an `Accept` header

  Between two requests in one test, call `$this->app['auth']->forgetGuards()`. Otherwise Laravel remembers the user from the first request, and a deleted token seems to work.
3.6 [x] Run `docker compose run --rm backend php artisan test` and `docker compose run --rm backend ./vendor/bin/pint --test`. Both must pass.

## 4. Shared database

Owner: Tasneem

4.1 [x] Tell Montaha that a migration is coming. Then run `docker compose run --rm backend php artisan migrate:status`. Only `create_personal_access_tokens_table` may be pending, and no unknown migration may be listed.
4.2 [x] Run `docker compose run --rm backend php artisan migrate`.

## 5. Docs and wrap-up

Owner: Tasneem (5.1–5.4), Montaha (5.5)

5.1 [x] Add the three endpoints, their errors and the bearer token scheme to `backend/openapi.yaml`.
5.2 [x] Add a short *API log-in* section to the root `README.md`: the three endpoints, the `Authorization` header, what `device_id` is, and a `curl` example.
5.3 [x] Check that no `.env` file, token or real email address is tracked by git.
5.4 [x] Go through [validation.md](validation.md) on macOS and tick its items.
5.5 [x] On Windows, run `docker compose run --rm backend composer install`, then check the **(both)** items in [validation.md](validation.md). Done by Montaha, as reported by Tasneem on 2026-12-31.
