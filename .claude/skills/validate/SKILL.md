---
name: validate
description: Validate a finished phase against its specs/YYYY-MM-DD-name/validation.md, fix what fails (recording the fix in plan.md), mark the phase complete in specs/roadmap.md, update CHANGELOG.md, then open a pull request and merge it into main only if it has no conflicts and checks pass. Use this whenever the user wants to validate, finish, wrap up, ship or merge a phase ("validate the phase", "is 0.2 done?", "let's merge this phase", "open the PR for this feature").
---

# Validate

A phase is merged only when every item in its validation.md is true. Two developers share `main`, so merging goes through a pull request, and anything that could surprise the other developer (conflicts, failing checks, big changes) is reviewed with a person first, not fixed silently.

## 1. Find the spec and check the plan

- The current branch is `feature/<phase>-<feature-name>`, and its spec folder is `specs/*-<feature-name>/`. If you're on `main`, stop and ask which phase to validate.
- If plan.md still has tasks without `[x]`, list them and ask whether to run `/implement` first. Don't validate half a phase.
- Make sure the working tree is clean, so what you validate is what gets merged.

## 2. Go through validation.md

For each item:

- If you can check it yourself (a command, a test run, an HTTP request, a file check), run it and look at the actual result. Use the project's tools: `docker compose run --rm backend php artisan test`, `docker compose run --rm recommender pytest`, `fvm flutter test`.
- If only a person can check it (an app on a simulator or emulator, the other developer's Windows or macOS machine, something on screen), ask the developer, and tick it only once they confirm.
- Tick passing items `[x]`. Never tick an item you didn't actually verify. An unchecked box is honest; a wrong tick lets a broken phase reach `main`.

## 3. When something fails, or the developer wants a change

Record the change in plan.md before making it, so the plan stays the true history of the phase:

- Add the fix as new numbered tasks, either in the group it belongs to or in a new group at the end, such as `## 7. Fixes from validation`.
- If it changes scope or a decision, update requirements.md too. If the change is a major one (new scope, new dependency, a reversed decision), ask the developer first.
- Implement it the same way the implement skill does (tests, `[x]` ticks, one commit), then check the failed item again.

## 4. Close the phase

1. **Roadmap:** mark the phase complete in `specs/roadmap.md` by adding ` ✅` to the end of its Phase cell, for example `| 0.2 | Database connection ✅ | ... |`. The feature-spec skill relies on this marker.
2. **Changelog:** update `CHANGELOG.md` with this branch's work, as described in *Changelog* below. Every merge to `main` needs a changelog entry, so don't skip this step or ask whether to do it. Show the developer the new entry.
3. **Commit:** commit validation.md, plan.md, the roadmap and the changelog together: `Complete phase <N>: <phase title>`.

## Changelog

`CHANGELOG.md` in the project root tells the team, and anyone reading later, what changed and when, in human terms. Each entry describes the work being merged; it doesn't repeat raw commit messages.

```markdown
# Changelog

All notable changes to this project, newest first.

## YYYY-MM-DD

- Short sentence about one change, in plain language, saying what is now possible or different (phase 0.2)
```

- One `## YYYY-MM-DD` heading per date, newest first. Never two headings for the same date: add to the existing one.
- Each bullet is one change someone on the team would care about. Merge commits that belong together ("add X", "fix typo in X", "tests for X") into one bullet. Leave out noise (merge commits, formatting-only changes).
- Mention the roadmap phase in brackets, and the PR number when there is one (`(#4)`).
- Be specific: "Laravel connects to Supabase PostgreSQL; first migration runs (phase 0.2)" rather than "Database work".

**This branch's entry:** find the work with `git log --date=short --pretty=format:'%ad %h %s' origin/main..HEAD` and `git diff --stat origin/main...HEAD`. The phase's requirements.md, which says what the phase delivers, usually makes the best bullets. Put them under today's date (`date +%F`), the day the work lands on `main`. Don't reword earlier entries unless the developer asks: they're the record of what was said then.

**If `CHANGELOG.md` doesn't exist yet:** first build the history from `git log --reverse --date=short --pretty=format:'%ad %h %s' origin/main`. Group the commits by date and write bullets for each date, reading a commit's diff (`git show --stat <hash>`) when its message doesn't say enough. Then add this branch's entry.

## 5. Pull request

1. Push the branch: `git push -u origin HEAD`.
2. Open the PR with `gh pr create --base main`. Write it for the other developer: what the phase delivers (the roadmap outcome), the main decisions, how it was validated, and anything that still needs a person to check. Link the spec folder.
3. Check whether it can merge:
   - `git fetch origin main`, then `gh pr view --json mergeable,mergeStateStatus,statusCheckRollup`. If `mergeable` is `UNKNOWN`, GitHub is still working it out: wait a few seconds and check again.
   - **Mergeable, no failing checks:** merge with `gh pr merge --squash --delete-branch`, then `git switch main`, `git pull --ff-only`, and delete the local branch if it's still there (`git branch -d <branch>`). Squash keeps one commit per phase on `main`.
   - **Conflicts, failing checks, or blocked** (for example, a required review): don't merge, and don't resolve conflicts on your own. Show the developer which files conflict (`git merge-tree --write-tree origin/main HEAD` lists them without touching the working tree) or which checks failed. Explain what changed on `main` in those files, and agree with the developer on how to resolve it. After resolving, run the tests again, push, and check again.

## 6. Hand over

Give the PR link, the new changelog entry, the validation results (what was verified and how, and what a person confirmed), any fixes added to plan.md, and the merge result: merged and branch deleted, or what's blocking it.
