---
name: replan
description: Apply a change of direction to the whole project: update specs/tech-stack.md, specs/mission.md, specs/roadmap.md, the feature specs and the code so they all reflect a new decision (a new testing framework, a new standard such as responsive web UI, a new tool, script or project file, a changed rule). Use this whenever the user wants to change how the project is built or what it must do across features ("we want to use X for tests", "the web UI should be responsive", "update the specs to reflect…", "change the tech stack", "from now on every feature should…"), even if they don't say "replan".
---

# Replan

The specs are the project's source of truth: a later developer (or Claude) reads them to decide what to build. A decision that lands in the code but not in the specs, or in one spec but not the others, makes the specs lie. Replanning keeps every layer consistent: product and tech docs, feature specs, then code and tests.

## 1. Understand the change

- Restate the change in one or two sentences: what changes, and why if the user said. If it's vague ("make it better on mobile"), ask what it means concretely before looking for impact.
- Check it against `specs/mission.md` and `specs/tech-stack.md`. If it conflicts with a guiding principle, the stack, or something out of scope, point that out first. For example, a JavaScript test runner where the stack has no JavaScript app, or web UI rules where the only web UI is the admin dashboard. The user may still want it, but they should choose knowingly.

## 2. Find everything it touches

Search the repo (`grep -rn` over `specs/` and the code) and list the impact by layer:

| Layer | Files |
|---|---|
| Product and tech | `specs/mission.md`, `specs/tech-stack.md`, `specs/roadmap.md` (a new phase, or changed outcomes) |
| Feature specs | Each `specs/YYYY-MM-DD-*/`. Note which phases are complete (✅ in the roadmap) and which are in progress |
| Code and config | Source, tests, `package.json` scripts, `composer.json`, `compose.yaml`, CI, README |

How each kind of spec is updated:

- **Completed phase specs** are history. Don't rewrite what was decided then. If the change affects them, add a dated note under their Decisions (`**Updated YYYY-MM-DD:** ...`) and, if code must change, put the work in this replan.
- **The in-progress spec and future specs** are updated directly: requirements, plan tasks (new tasks unticked) and validation items.

## 3. Agree on the plan before editing

A replan is a major change by definition, so show the impact list first and ask (with AskUserQuestion) about:

- the scope: docs only, or docs and code now
- where the work goes: the current feature branch if the change belongs to that phase, otherwise a new branch `replan/<short-name>` from an up-to-date `main`
- any real choices: versions, script names, how strict a new standard is

## 4. Make the change, top-down

1. `specs/tech-stack.md` and `specs/mission.md` first, so they state the new rule.
2. Then `specs/roadmap.md`, if phases or outcomes change.
3. Then the feature specs, as in step 2.
4. Then code, config and tests. Use the project's tools (`docker compose run --rm backend ...`, `docker compose run --rm recommender ...`, `fvm flutter ...`), add dependencies only through them so lockfiles stay correct, and run every affected test suite. A new test framework or script should come with at least one real test passing in it.
5. Update the README if commands or setup steps changed.

Commit in logical steps (specs, then code), with messages that say what changed: `Replan: use responsive layout for the admin dashboard`.

## 5. Hand over

List every file changed, grouped by layer, the test results, and anything you left out or that needs a person to check (for example, the other developer's machine). If this was done on a feature branch, `/validate` will add it to the changelog when the phase merges. On a `replan/` branch, add a `CHANGELOG.md` entry yourself, following the *Changelog* section of `.claude/skills/validate/SKILL.md`, and suggest opening a PR. The other developer should see a replan in review, not discover it after the merge.
