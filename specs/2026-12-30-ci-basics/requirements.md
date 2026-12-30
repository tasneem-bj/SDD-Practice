# Requirements: Phase 0.4 CI basics

## Context

Fourth phase of **Stage 0: Foundation** in [roadmap.md](../roadmap.md).

> **Outcome:** Tests and lint run automatically for all three projects.

Components and their roles come from [tech-stack.md](../tech-stack.md):

| Component | Role in this phase |
|---|---|
| Laravel (`backend/`) | Pest tests and Pint run in CI |
| Flutter (`mobile/`) | Tests, the analyzer and the format check run in CI |
| Python service (`recommender/`) | pytest runs in CI; gets its first linter, Ruff |

Until now each developer ran the checks by hand on their own machine. From this phase on, GitHub runs them on every pull request, and a pull request with a failing check can't be merged.

Mission principle: **Privacy of child data.** CI never connects to the shared Supabase database and needs no secrets. Making the repo public (Decision 5) exposes code and specs, never credentials or data.

Branch: `feature/0.4-ci-basics`

## Scope

### In scope

- One GitHub Actions workflow, `.github/workflows/ci.yml`, that runs on every pull request to `main` and on every push to `main`. It has three jobs, which run in parallel:

  | Job | Checks |
  |---|---|
  | `backend` | `./vendor/bin/pint --test`, `php artisan test` |
  | `mobile` | `dart format` check, `flutter analyze`, `flutter test` |
  | `recommender` | `ruff check`, `ruff format --check`, `pytest` |

- Ruff added to `recommender/`, with a `ruff.toml`.
- The repo made public, after checking that nothing private is in it.
- Branch protection on `main` that requires the three jobs to pass.
- The README lists the lint commands and explains CI.

### Out of scope (later phases)

| Item | Phase |
|---|---|
| Arabic texts and RTL layout | 0.5 |
| Building the dashboard assets (`npm run build`) in CI | 1.6, when the dashboard first uses them |
| Building the Android and iOS apps in CI | Not planned; needed at release at the earliest |
| Deployment | Not planned in the roadmap |
| Test coverage reports, and static analysis for PHP and Python types | Not planned |

## Decisions

1. **Owner:** the three jobs live in one workflow file, so splitting them would put both developers in the same file. Decision: **Montaha implements the phase.** Two things need Tasneem: the GitHub settings in group 3, because only the repo owner can change them, and the check on macOS.
2. **Toolchain for Laravel and Python:** both run through Docker Compose on the developers' machines. Decision: **CI uses the same `compose.yaml`, image and commands.** A pass on a developer's machine then means the same in CI, and versions stay pinned in one place. The backend image takes longer to build than a native PHP setup, so CI caches its layers.
3. **Toolchain for Flutter:** Flutter doesn't run in Docker. Decision: **the `subosito/flutter-action` action, which reads the version from `.fvmrc`.** The version isn't repeated in the workflow. CI calls plain `flutter`, because the action installs exactly that version; developers keep using `fvm flutter`.
4. **Python lint:** `recommender/` had no linter. Decision: **Ruff, for both lint and formatting**, pinned in `requirements.txt` like the other packages. It is one tool with one config file, and it checks style as Pint does. For the same reason CI also checks `dart format`; the current Dart code already passes.
   `ruff.toml` ignores the `EXE001` and `EXE002` rules. Docker on Windows shows every mounted file as executable, so `EXE002` fails there on correct code. Seen on 2026-12-30 with Ruff 0.17.8.
5. **Enforcement:** the repo was private on GitHub's free plan, which has no branch protection for private repos. Decision: **make the repo public and require the three checks on `main`.** GitHub then blocks a failing pull request itself.
   - Going public can't really be undone: anyone may copy the repo while it is public. So the whole history, all branches, pull requests and issues are checked for secrets, and both developers must agree. The switch was made on 2026-12-30, and the full scan ran just after it.
   - The scan found no `.env` files, keys or passwords. It did find the authors' names and Gmail addresses in the commits, which are now public too.
   - There is no license file, so others may read the code but get no permission to reuse it. Adding one is a separate choice.
6. **Branch protection rules:** Decision: **pull request required, the three checks required, no approval required, and no bypass for admins.** Requiring an approval would stop a developer from merging their own phase when the other is away. Without the admin rule, the checks wouldn't bind the repo owner.
7. **Every job runs on every pull request:** skipping a job when its folder didn't change would save time, but GitHub leaves a required check "Pending" forever when a path filter skips its workflow. Decision: **no path filters.**
8. **Secrets:** pull requests to a public repo can come from strangers. Decision: **the workflow uses no secrets, has read-only permissions (`contents: read`), and never uses `pull_request_target`.** The Laravel tests need only a copy of `.env.example` and a generated `APP_KEY`; they run on in-memory SQLite. Actions made by GitHub and Docker are pinned to a major version, and the third-party Flutter action to a commit hash.
9. **File ownership in CI:** the backend container runs as user 1000, while GitHub's runner owns the files under another user, so `composer install` couldn't write to `backend/`. Decision: **the job hands `backend/` to user 1000 first (`sudo chown -R 1000:1000 backend`).** The Dockerfile stays unchanged.
