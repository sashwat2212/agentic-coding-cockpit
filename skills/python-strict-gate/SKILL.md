---
name: python-strict-gate
description: Enforce workspace-local .venv/bin/ruff, strict .venv/bin/pyright, and targeted pytest through RTK before claiming completion on Python changes in typed Python repositories.
---

# Python Strict Gate

Mandatory verification sequence before claiming any Python edit is complete.

## Rules
- Always invoke the **workspace-local** virtualenv binaries (`./.venv/bin/ruff`, `./.venv/bin/pyright`, `./.venv/bin/pytest`)—never rely on mismatched global Python installs.
- Never read `uv.lock` or `.venv/`; inspect `pyproject.toml` for dependency and tool configuration.
- Do not weaken tests or add blind `# type: ignore` / `# noqa` suppressions to force a green run.

## Verification Sequence
Run all three checks from the repository root (RTK compresses command output automatically via hook):

```bash
# 1. Lint & import/style hygiene
.venv/bin/ruff check --force-exclude <modified_paths>

# 2. Strict static type checking
.venv/bin/pyright <modified_paths>

# 3. Targeted tests (add -m "not cuda" on CPU/macOS hosts for GPU repos)
.venv/bin/pytest <relevant_test_paths> -q
```

## Edge-Case Checklist
- Empty inputs, `None`, boundary lengths, and invalid types.
- Error paths: confirm exceptions fail cleanly with actionable messages.
- If a repo defines `extend-exclude` (e.g., planted vulnerability fixtures), rely on `--force-exclude` rather than hand-editing fixture directories.
