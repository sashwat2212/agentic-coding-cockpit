# <repo-name> — Agent Guide

One-sentence summary of what this repository builds and its primary runtime targets.

- **Visibility:** PUBLIC (`MIT` / `Apache-2.0`) or PRIVATE (add `.agents/rules/privacy-routing.md` for private repos).
- **Worktrees:** Parallel branches via `worktrunk` (`wt switch -c <branch>`); `.worktreeinclude` copies local env files.

## Repo Layout
- `src/<pkg>/` — Core application/library code
- `ui/` — Frontend workspace (if applicable)
- `tests/` — Automated test suite

## Canonical Commands
- Lint: `.venv/bin/ruff check src tests`
- Typecheck (strict): `.venv/bin/pyright`
- Tests: `.venv/bin/pytest -q`
- UI typecheck / build: `cd ui && npx tsc --noEmit` / `cd ui && npm run build`

## Hard Invariants
- Never read `uv.lock`, `package-lock.json`, `.venv/`, `node_modules/`, `dist/`, or secret `.env` files. Inspect `pyproject.toml`, `package.json`, and `.env.example` instead.
- Keep `AGENTS.md` under 2 KB; move domain-specific rules into `.agents/rules/*.md` with `glob` or `model_decision` triggers.
- Prefer `ctx7 docs` for up-to-date library APIs and `agent-browser` for UI verification over bulky MCP schemas.

## Progressive Rules & Tasks
- Scoped rules live in `.agents/rules/` (`python-strict.md`, `ui-react.md`, `privacy-routing.md`).
- Shared task graph lives in `.beads/` (`bd list` / `bd ready`).
