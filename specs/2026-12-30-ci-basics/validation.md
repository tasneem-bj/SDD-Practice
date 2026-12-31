# Validation: Phase 0.4 CI basics

The phase can be merged when every item below is true on a fresh clone of the `feature/0.4-ci-basics` branch. Items marked **(both)** are checked on macOS and on Windows.

## CI

- [x] The phase's pull request shows three checks, `backend`, `mobile` and `recommender`, and all three pass. *Passed 2026-12-30 (#14).*
- [x] The `backend` log shows Pint and the Pest tests running, and `DatabaseTest` ("runs on in-memory SQLite") passing. *Passed 2026-12-30 (#14).*
- [x] The `mobile` log shows the Flutter version in `.fvmrc`, and the format check, the analyzer and the tests running. *Passed 2026-12-30 (#14).*
- [x] The `recommender` log shows `ruff check`, `ruff format --check` and `pytest` running. *Passed 2026-12-30 (#14).*
- [x] Pushing a new commit to the pull request starts a new run. *Passed 2026-12-30 (#14).*

## Failing checks block the merge

- [x] On the temporary pull request from `chore/ci-red-test`, all three jobs fail, and `gh pr view --json mergeStateStatus` returns `BLOCKED`. *Passed 2026-12-30 (#15).*
- [x] That pull request is closed without merging, and its branch is deleted. *Passed 2026-12-30.*
- [x] `gh api repos/tasneem-bj/SDD-Practice/branches/main --jq '.protected, .protection.required_status_checks.contexts'` shows `true` and the three checks. *Passed 2026-12-30.*
- [x] Tasneem confirms in the repo settings that *Do not allow bypassing the above settings* is on. *Confirmed 2026-12-30; the GitHub API also reports `enforcement_level: everyone`.*

## Local lint

- [x] **(both)** `docker compose run --rm recommender ruff check .` and `docker compose run --rm recommender ruff format --check .` report no issues. *Windows: passed 2026-12-30. macOS: passed, reported 2026-12-30.*
- [x] **(both)** `docker compose run --rm recommender pytest` passes. *Windows: passed 2026-12-30. macOS: passed, reported 2026-12-30.*
- [x] `docker compose run --rm backend ./vendor/bin/pint --test` and `docker compose run --rm backend php artisan test` pass. *Passed 2026-12-30.*
- [x] `cd mobile && fvm flutter analyze`, `fvm flutter test` and `fvm dart format --output=none --set-exit-if-changed lib test` pass. *Passed 2026-12-30.*

## Secrets and privacy

- [x] The secret scan of all branches, pull requests and issues found nothing. *Passed 2026-12-30, run just after the repo went public (see plan.md, 3.1).*
- [x] Both developers agreed to the repo being public. *Agreed 2026-12-30 (Tasneem's agreement reported by Montaha).*
- [x] `gh repo view --json visibility` returns `PUBLIC`. *Passed 2026-12-30.*
- [x] `ci.yml` has `permissions: contents: read`, and `grep -nE 'secrets\.|pull_request_target' .github/workflows/ci.yml` returns nothing. *Passed 2026-12-30.*
- [x] No `.env` file is tracked: `git ls-files | grep -E '(^|/)\.env$'` returns nothing. *Passed 2026-12-30.*

## Docs

- [x] The README lists the lint commands, explains CI, and says that the repo is public. *Passed 2026-12-30.*
