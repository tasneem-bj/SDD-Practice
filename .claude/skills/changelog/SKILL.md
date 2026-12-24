---
name: changelog
description: Create or update CHANGELOG.md in the project root, with a heading for each date and bullets for what changed. Builds the history from git commits when there's no changelog yet, and adds the current branch's work before a merge. Use this whenever the user wants to update, write or fix the changelog, record what changed, or is about to merge a branch ("update the changelog", "add this to the changelog", "what changed this week? write it down").
---

# Changelog

`CHANGELOG.md` tells the team, and anyone reading later, what changed and when, in human terms. The validate skill runs these steps before every phase merge; run this skill on its own for the first build from git history, for merges that don't go through validate (such as a replan), or to fix an entry. Each entry should describe the work being merged, not repeat raw commit messages.

## Format

```markdown
# Changelog

All notable changes to this project, newest first.

## YYYY-MM-DD

- Short sentence about one change, in plain language, saying what is now possible or different (phase 0.2)
```

- One `## YYYY-MM-DD` heading per date, newest first. Never two headings for the same date: add to the existing one.
- Each bullet is one user-visible or team-visible change. Merge commits that belong together ("add X", "fix typo in X", "tests for X") into one bullet. Leave out pure noise (merge commits, formatting-only changes) unless it matters to someone.
- Mention the roadmap phase in brackets when the work belongs to one, and the PR number if there is one (`(#4)`).
- Be specific: "Laravel connects to Supabase PostgreSQL; first migration runs (phase 0.2)" rather than "Database work".

## If there's no CHANGELOG.md yet

Build it from history: `git log --reverse --date=short --pretty=format:'%ad %h %s' main`. Group the commits by date and write bullets for each date as described above. Read a commit's diff (`git show --stat <hash>`) when its message doesn't say enough to describe it.

## Before a merge (the usual case)

1. Find the work being merged: `git log --date=short --pretty=format:'%ad %h %s' origin/main..HEAD`, plus `git diff --stat origin/main...HEAD` for the overall picture. If the branch has a spec folder, its requirements.md says what the phase delivers, which usually makes the best bullets.
2. Add the bullets under today's date (`date +%F`), which is the date the work lands on `main`, not the dates of each commit. If today's heading already exists, add to it.
3. Don't change or reword earlier entries unless the user asks. They're the record of what was said then.
4. Show the user the new entry, then commit it on the branch: `Update changelog`. This way it goes into `main` with the PR.

If you're on `main` with nothing to merge, add entries for commits on `main` newer than the latest date in the changelog.
