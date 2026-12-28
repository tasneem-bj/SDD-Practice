---
name: feature-spec
description: Start the next roadmap phase the spec-driven way. Finds the next phase in specs/roadmap.md, creates its feature branch, interviews the user, then writes specs/YYYY-MM-DD-feature-name/ with requirements.md, plan.md and validation.md. Use this whenever the user wants to spec, plan or start a phase or feature ("next phase", "spec 0.2", "let's start the health check", "write the spec for…"), even if they don't say "feature spec". Optional argument: a phase number such as 0.3, to pick that phase instead of the next one.
---

# Feature spec

This repo is built spec-first: every roadmap phase gets a short spec before any code is written. Two developers (one on macOS, one on Windows) work in parallel, so a spec has to be clear enough that either of them can implement it alone, and specific enough that "done" isn't a matter of opinion.

## 1. Sync with main

The other developer may have merged phases, completed roadmap items or pushed new branches since this machine last pulled. Every later step (which phase is next, what the specs and code already say) depends on seeing their work, so sync before anything else.

1. `git status`: if there are uncommitted changes, stop and ask the developer what to do with them (commit them on their branch, stash them, or discard them). Don't carry them onto `main` or onto the new branch.
2. `git fetch origin --prune`: updates the list of remote branches, so you can see phases the other developer has started.
3. `git switch main && git pull --ff-only`.
   - If the pull refuses because local `main` has commits that aren't on `origin/main`, don't force anything. Show the developer those commits (`git log origin/main..main --oneline`) and ask how to handle them. Work normally reaches `main` through a PR.
4. Tell the developer in one line what came in (`git log --oneline ORIG_HEAD..HEAD`), or that `main` was already up to date. After a sync, also say if `compose.yaml`, `docker/`, `.fvmrc` or a lockfile changed, since the README's *After pulling changes* steps then apply.

## 2. Find the phase

- If the user gave a phase number (`$ARGUMENTS`), use that phase.
- Otherwise, the next phase is the first row of `specs/roadmap.md` (in order: Stage 0 first, top to bottom) that is neither complete (a ✅ after its name, added by the validate skill) nor already specced. To see which phases have specs, read the `Branch:` line in each `specs/*/requirements.md`. The branch name holds the phase number (`feature/0.1-project-skeletons` is phase 0.1). Also check `git branch -a` (fresh after the fetch) for a `feature/<phase>-*` branch, in case the other developer has started a phase whose spec isn't on `main` yet. Skip that phase, and mention it.
- Tell the user which phase you picked and its outcome from the roadmap, in one line.

## 3. Make the branch

- Create the branch from the `main` you just synced (`git switch -c <branch>`).
- Branch name: `feature/<phase>-<feature-name>`, for example `feature/0.3-health-check`. `<feature-name>` is a short kebab-case form of the phase title, and the same name is used for the spec folder.
- Don't push or commit yet: the user decides that after reviewing the spec.
- A spec describes changes; it doesn't make them. If writing it reveals that something outside the new folder must change (mission.md, tech-stack.md, an earlier spec), don't edit it here: ask the developer, and suggest `/replan`.

## 4. Read before asking

Read these so your questions are informed rather than generic:

- `specs/mission.md`: purpose, guiding principles (safety first, not a doctor, privacy…), and what's out of scope.
- `specs/tech-stack.md`: components, responsibilities and cross-cutting standards. The *Dev environment* row matters for every spec: backend and recommender run through `docker compose`, Flutter through `fvm flutter`.
- `specs/roadmap.md`: the phase's outcome, and the phases right before and after it. Their outcomes set this phase's scope boundary: anything that belongs to a later phase goes in *Out of scope*, with that phase's number.
- The most recent spec folder in `specs/`, as the style reference to match.
- The code the phase touches, if it exists, so you don't ask questions the code already answers.
- **For any phase with UI** (Flutter screens or admin dashboard pages): the matching screens in the Google Stitch project "Remix of Arabic Baby Care Onboarding App Edited" (project ID `14292862199377992446`), read through the Stitch connection (see *UI designs* in `specs/tech-stack.md`). Use only this Stitch project. Never read or use screens from any other Stitch project, including the shared Arabic Baby Care Onboarding App, even if their names are similar. If you can't tell which screens match, or the Stitch connection isn't set up, ask the developer.

## 5. Interview the user (before writing anything to disk)

Use the AskUserQuestion tool, with questions grouped by the three files. Ask about real open decisions: things the roadmap, mission and tech stack don't settle. Don't ask about things that already have a sensible default. Use those as the recommended option, and mention them so the user can object.

Typical groups:

- **Requirements:** scope edges (what's in, what waits for which later phase), and the main design choices (endpoint shape, data fields, libraries, where logic lives).
- **Plan:** who owns which task group (see the roadmap's Owner column), how to split the work so the two developers can work in parallel without touching the same files (for example backend vs mobile task groups), and the order of task groups.
- **Validation:** what proves it works: which tests, what to check by hand, and whether it must be checked on both macOS and Windows or on iOS and Android.

One AskUserQuestion call can hold up to 4 questions, so usually one question per group fits in one call. Make a second call only if the answers open new questions. Put the recommended option first, and make each question understandable on its own, since the user may see only the dialog.

## 6. Write the spec

Create `specs/YYYY-MM-DD-<feature-name>/`, using today's date (`date +%F`). Write three files, in the same voice as the earlier specs: plain, short sentences; tables where they make comparison easy; no filler.

### requirements.md: scope, decisions, context

```markdown
# Requirements: Phase <N> <Phase title>

## Context
Where it sits in the roadmap (quote the outcome), which components it touches and their roles (from tech-stack.md), and any relevant mission principle.

Branch: `feature/<phase>-<feature-name>`

## Scope
### In scope
### Out of scope (later phases)
| Item | Phase |

## UI designs
Only for a phase with UI.
Stitch project: Remix of Arabic Baby Care Onboarding App Edited (`14292862199377992446`)
The screens this phase builds, one row each:
| Screen (as named in Stitch) | Screen ID | Used for |

## Decisions
1. **<Topic>:** the fact or constraint that forced a choice. Decision: **<what was chosen>**, and why.
```

For a phase with UI, list every matching Stitch screen under *UI designs*: its name exactly as Stitch shows it and its screen ID (from the Stitch connection), with the project ID line above the table, so the developer can check each screen. Every screen must come from project `14292862199377992446`. The designs set the look; texts and behavior follow the specs, and where a design differs from them, record the difference as a decision (the specs win).

Record every answer from the interview as a numbered decision, with its reason. The reason is what lets a later developer tell whether the decision still holds.

### plan.md: numbered task groups

```markdown
# Plan: Phase <N> <Phase title>

See [requirements.md](requirements.md) for scope and decisions, and [validation.md](validation.md) for merge criteria.

## 1. <Task group>

Owner: <Tasneem | Montaha | Both>

1.1 <Small, concrete task: one commit's worth>
1.2 ...
```

- Each group should be something one developer can own, and has an `Owner:` line. Take the owner from the phase's Owner column in `specs/roadmap.md`. If it says Both, split the groups between Tasneem and Montaha so they touch different files, and ask the developer to confirm the split in the interview. If it says TBD, ask who owns the phase. Where the two developers can work in parallel, make the groups follow that split, and say which groups depend on which.
- Write the actual commands: `docker compose run --rm backend php artisan test`, `fvm flutter test`. Never plain `php`, `composer`, `python` or `flutter`, since nobody installs those on their machine.
- Include the tests next to the code they cover, not as a final group.
- End with a wrap-up group: docs and README updates, and going through validation.md.

### validation.md: how to know it can be merged

```markdown
# Validation: Phase <N> <Phase title>

The phase can be merged when every item below is true on a fresh clone of the `feature/<phase>-<feature-name>` branch.

## <Group>
- [ ] <A check someone can do and get a yes/no answer>
```

Every item should be checkable: a command and its expected result, or a specific thing to see on screen. "Works well" is not checkable; "`GET /api/v1/health` returns 200 with `{"status":"ok"}`" is. Include tests passing, the behaviour the roadmap outcome promises, the mission's safety, privacy and disclaimer rules where they apply, and that no secrets are committed.

## 7. Hand over

Tell the user the branch name, list the three files with links, and give the decisions in a few lines. If any decision is a judgment call they may want to revisit, say which one. Ask whether to commit and push the spec.
