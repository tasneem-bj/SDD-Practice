---
name: implement
description: Implement the remaining task groups of the current phase's spec (specs/YYYY-MM-DD-name/plan.md), group by group, with tests, ticking each task as it's done. Use this whenever the user wants to build, code or continue a phase that already has a spec ("implement the remaining task groups", "implement the plan", "continue phase 0.2", "do group 3"). Optional argument: the task group numbers to do, such as "2" or "2-3"; without it, every group not yet done.
---

# Implement

The spec for this phase was agreed before any code was written. Your job is to turn the plan into working code without quietly changing what was agreed. Two developers work on this repo in parallel, so small, clear commits and sticking to the plan matter more than cleverness.

## 1. Find the spec

- The current branch is `feature/<phase>-<feature-name>`. The spec folder is `specs/*-<feature-name>/` (its requirements.md has the same `Branch:` line). If you're on `main` or the spec can't be found, stop and ask which phase to work on.
- Read `requirements.md`, `plan.md` and `validation.md` in full, and skim `specs/tech-stack.md`. Decisions in requirements.md are binding. validation.md tells you what "done" will be checked against, so build toward it.
- **For any phase with UI:** read the screens listed under *UI designs* in requirements.md from the Google Stitch project "Remix of Arabic Baby Care Onboarding App Edited" (project ID `14292862199377992446`), through the Stitch connection, before building them (see *UI designs* in `specs/tech-stack.md`). Use only this Stitch project. Never read or use screens from any other Stitch project, including the shared Arabic Baby Care Onboarding App, even if their names are similar. If requirements.md names a different project ID, stop and ask. Match their colors, fonts, spacing, corner radius, components and layout. Admin dashboard: convert the Stitch HTML + Tailwind into Blade templates. Flutter: rebuild the screens in Flutter; the HTML is a reference only. Texts and behavior follow the specs: if a design differs from them, the specs win. If the phase has UI but requirements.md lists no screens, find the matching screens in that project, propose the list to the developer, and add it to requirements.md once they agree, in the format the feature-spec skill uses: the project ID line, then each screen's name exactly as Stitch shows it and its screen ID. If the Stitch connection isn't set up, stop and ask.

## 2. Sync with main

A phase can take days, and the other developer keeps merging into `main` meanwhile. Bring their work into this branch before building, so conflicts show up now, while they're small, rather than at the PR.

1. `git status`: if there are uncommitted changes, stop and ask the developer what to do with them before going on.
2. `git fetch origin --prune`, then see what's new: `git log --oneline HEAD..origin/main`. If nothing is new, say so and go to step 3.
3. Merge it in: `git merge origin/main`. Use a merge, not a rebase: the branch may already be pushed, and `/validate` squash-merges the PR, so the extra merge commit doesn't end up on `main`.
4. **If it conflicts,** don't resolve it on your own. Run `git merge --abort` to go back to where you were, show the developer which files conflict and what changed on `main` in them, and agree on how to resolve it together.
5. If the merge brought in changes to `compose.yaml`, `docker/`, `.fvmrc` or a lockfile, follow the README's *After pulling changes* steps. Then run the test suites of the projects this phase touches, so you know they pass before you change anything.
6. Tell the developer in one line what came in from `main`.

## 3. Pick the task groups

- Tasks already done are marked `[x]` in plan.md (`1.2 [x] ...`). The remaining groups are the ones with unmarked tasks.
- If the user gave group numbers (`$ARGUMENTS`), do only those.
- Otherwise, do only the remaining groups whose `Owner:` line names the developer you're working with (Tasneem or Montaha), or says Both. If you don't know who you're working with, ask before you start, so you don't build the other developer's part. Groups owned by the other developer are left alone, even when they're unfinished.
- Respect dependencies between groups: if a group needs one that isn't done, say so and do that one first, or stop and ask.
- Say which groups you're about to do, in one line, then start.

## 4. Work one group at a time

For each group, in order:

1. Do its tasks in order. Write the tests that go with the code as you go, not at the end.
2. Use the project's tools, never ones installed on the machine: `docker compose run --rm backend ...` for Laravel, PHP, Composer and npm, `docker compose run --rm recommender ...` for Python, and `fvm flutter ...` for Flutter. Add dependencies only with the tools (`composer require`, `npm install <pkg>`, `fvm flutter pub add`, a pinned line in `requirements.txt`), so the lockfiles stay correct.
3. Run that project's tests. Fix failures before you move on.
4. Mark each finished task `[x]` in plan.md.
5. Commit the group on the feature branch, with the tests and the plan.md ticks in the same commit. Message: `Phase <N>: <group title>`. Don't push. The validate skill pushes and opens the PR.

## Migrations on the shared dev database

Both developers use one shared Supabase dev database (see *Rules for the shared dev database* in `specs/tech-stack.md`). Tests never touch it: they run on in-memory SQLite. When you need to run migrations against it:

1. Run `docker compose run --rm backend php artisan migrate:status` first. If it lists migrations that this branch doesn't have, the other developer has migrated from their branch. Stop, show the developer what you found, and agree on the order before migrating. Also raise it if a pending migration on this branch drops, renames or changes a column that the other developer's code might use.
2. Only then run `php artisan migrate`.
3. Never run `migrate:fresh`, `migrate:reset`, `migrate:rollback` or `db:wipe` against it on your own. If the developer asks for one, first warn them that it changes the database for both developers, and run it only after they confirm.
4. New migrations only add (tables, nullable columns). Write seeders that are safe to run twice.

## 5. Ask before major changes

Stop and ask the developer (with AskUserQuestion when there's a clear choice) before you:

- go against or around a decision in requirements.md, or do work the spec lists as out of scope
- add a dependency, a service or a tool the spec doesn't mention, or change a pinned version (`.fvmrc`, `docker/`, an image tag)
- delete or rewrite files outside what the plan names, or change shared config (`compose.yaml`, `.gitattributes`, CI)
- change a database migration that has already been merged to `main`

If the plan turns out to be wrong or incomplete, don't silently drift away from it. Propose the change, and once the developer agrees, update plan.md (and requirements.md if a decision changes) in the same commit as the code.

## 6. Hand over

Report which groups are done and what's still open, the test results (with output if anything fails), and anything you changed from the plan and why. When every group is done, suggest running `/validate`.
