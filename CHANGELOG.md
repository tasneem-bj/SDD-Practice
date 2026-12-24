# Changelog

All notable changes to this project, newest first.

## 2026-12-24

- Authentication moves from Laravel Sanctum to Supabase Auth for parents and admins; roadmap phases 1.1–1.8 updated to match (replan)
- Development uses one shared Supabase dev database with migration rules (check `migrate:status` first, no `migrate:fresh` or rollbacks, migrations only add); automated tests use in-memory SQLite (replan)
- Roadmap phases and plan task groups get an owner (Tasneem, Montaha or Both); the `implement` skill builds only the developer's own groups (replan)
- Team member's name corrected to Montaha
- Workflow skills for the spec-driven process: `feature-spec`, `implement`, `validate` (with changelog updates and merging through a PR) and `replan`; `feature-spec` and `implement` sync with `main` first
- Shared dev environment for macOS and Windows: Laravel and the Python service run in Docker Compose (PHP 8.4, Composer 2, Node 24, Python 3.11), Flutter is pinned with FVM, and line endings are kept as LF (#1)
- Phase 0.1 spec (project skeletons), with PHP 8.4 chosen for Laravel 13
- Project mission, tech stack and roadmap
