# Plan: Phase 0.4 CI basics

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

Group 2 needs group 1 (CI runs Ruff). Group 3 needs group 2, because the checks must exist before they can be required. Group 4 comes last.

## 1. Python lint

Owner: Montaha

1.1 [x] Add `ruff==0.17.8` to `recommender/requirements.txt`. The container installs it on the next run.
1.2 [x] Add `recommender/ruff.toml`: `target-version = "py311"`, and ignore `EXE001` and `EXE002`, with a comment giving the reason (Decision 4). Keep Ruff's other defaults.
1.3 [x] Add `.ruff_cache/` to `recommender/.gitignore`.
1.4 [x] Run `docker compose run --rm recommender ruff check .`, `docker compose run --rm recommender ruff format --check .` and `docker compose run --rm recommender pytest`. All must pass.

## 2. CI workflow

Owner: Montaha

2.1 [x] Add `.github/workflows/ci.yml` with the triggers `pull_request` (to `main`) and `push` (to `main`), `permissions: contents: read`, and a `concurrency` group that cancels the older run when a pull request gets a new push. Every job runs on `ubuntu-latest` with `timeout-minutes: 15`. In every job, a failed check doesn't stop the checks after it (`if: ${{ !cancelled() }}`), so one run shows every problem.
2.2 [x] Add the `recommender` job: check out, then run the three commands from 1.4.
2.3 [x] Add the `backend` job:
  - check out, and run `sudo chown -R 1000:1000 backend`
  - build `docker/backend` with `docker/build-push-action`, tagged `child-health-backend-dev` (the image name in `compose.yaml`), loaded into Docker, with the GitHub Actions layer cache
  - copy `backend/.env.example` to `backend/.env` (with `sudo`, keeping user 1000 as the owner)
  - `docker compose run --rm backend composer install --no-interaction --no-progress`
  - `docker compose run --rm backend php artisan key:generate`
  - `docker compose run --rm backend ./vendor/bin/pint --test`
  - `docker compose run --rm backend php artisan test`
2.4 [x] Add the `mobile` job, working in `mobile/`:
  - check out, and set up Flutter with `subosito/flutter-action`, pinned to a commit hash with its version in a comment (v2.24.0 is `65e5822761c45b7f5db6a348c78e39e77e3ff2dc`), with `flutter-version-file: .fvmrc` and `cache: true`
  - `flutter pub get --enforce-lockfile`
  - `dart format --output=none --set-exit-if-changed lib test`
  - `flutter analyze`
  - `flutter test`
2.5 [x] Push the branch and open a **draft** pull request to `main`, so the workflow runs. Fix it until all three jobs pass. `/validate` later uses this same pull request instead of opening a new one.

## 3. Public repo and branch protection

Owner: Montaha (3.1), Both (3.2), Tasneem (3.3–3.4, as the repo owner)

3.1 [x] Check what going public would show: scan every branch's history with a secret scanner (for example `gitleaks`, run with Docker), and read through the pull requests, their comments and the issues for passwords, the Supabase host or project ref, and API keys. If anything turns up, stop: change that credential first, then agree on what to do about the history. Done on 2026-12-30, just after the repo went public instead of before: gitleaks 8.30.1 on all 52 commits (every branch and pull request) and on the pull request text found nothing, and neither did a search for the real `backend/.env` values from Montaha's machine. There were no comments or separate issues.
3.2 [x] Both developers agree to go public, knowing that their names and commit email addresses become visible. To hide the address in future commits, turn on *Keep my email addresses private* in the GitHub email settings and use the `noreply` address in `git config user.email`. Old commits keep the old address. Done on 2026-12-30: Tasneem agreed, as reported by Montaha.
3.3 [x] Make the repo public: Settings → General → Danger Zone → Change visibility. Done on 2026-12-30.
3.4 [x] Protect `main`: Settings → Branches → Add classic branch protection rule, for `main`: (Approved and added by Tasneem, 2026-12-30.)
  - Require a pull request before merging, with *Require approvals* off
  - Require status checks to pass: `backend`, `mobile` and `recommender`
  - Do not allow bypassing the above settings
3.5 [x] Owner: Montaha. Prove that it blocks: from this branch, make a temporary branch `chore/ci-red-test` with one failing test in each project, and open a pull request to `main`. All three jobs must fail and GitHub must refuse the merge. Close the pull request without merging and delete the branch. Done on 2026-12-30 with #15: all three jobs failed and the merge was `BLOCKED`.

## 4. Docs and wrap-up

Owner: Montaha (4.1–4.3), Tasneem (4.4)

4.1 [x] Update the root `README.md`:
  - add the lint commands to *Daily commands*: Pint, `fvm flutter analyze`, `fvm dart format lib test`, `ruff check .` and `ruff format .`
  - add a short *CI* section: what runs and when, that a pull request with a failing check can't be merged, and where to read the log
  - state that the repo is public, so nothing private goes into commits, pull requests or issues
4.2 [x] Check that no `.env` file or credentials are tracked by git.
4.3 [x] Go through [validation.md](validation.md) and tick the items.
4.4 [x] On macOS, check the items marked **(both)** in [validation.md](validation.md). Done by Tasneem, as reported by Montaha on 2026-12-30.
