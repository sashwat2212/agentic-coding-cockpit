---
trigger: glob
globs: "**/*.py, **/pyproject.toml"
---
- Run `.venv/bin/ruff check` and `.venv/bin/pyright` (strict mode) on every modified Python file before claiming completion.
- Never read `uv.lock` or `.venv/`; inspect `pyproject.toml` and use `ctx7 docs` for library APIs.
- Keep functions explicitly typed to satisfy strict pyright checks and avoid `type: ignore` unless justified in a comment.
- Run targeted `.venv/bin/pytest` tests for every modified module and include edge-case coverage.
