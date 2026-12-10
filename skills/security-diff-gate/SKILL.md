---
name: security-diff-gate
description: Chain ast-grep (sg) structural scans with differential review and insecure-defaults checklists on security-sensitive diffs, parsers, sandbox verifiers, and planted-vulnerability benchmarks.
---

# Security Diff Gate

Fail-closed security verification loop for diffs touching parsers, subprocess runners, sandbox verifiers, SARIF emitters, or policy/auth boundaries (such as `dasv`).

## Workflow
1. **Structural scan with `ast-grep` (`sg`)**:
   - Scan modified files for dangerous sinks: `shell=True`, `yaml.load` (without `SafeLoader`), `eval`/`exec`, `pickle.loads`, unvalidated path joins, and unchecked return codes.
   - Run `ast-grep scan` if the repo defines `sgconfig.yml`.
2. **Variant analysis across siblings**:
   - Whenever you fix a security bug or construct-validity flaw in one adapter/parser, immediately search all sibling adapters with `ast-grep -p '<pattern>'` to verify the same bug does not exist elsewhere.
3. **Fail-closed audit**:
   - Timeouts, malformed JSON/YAML, non-zero exit codes, symlink escapes, and missing required fields must fail closed (reject/error), never default to pass/allow.
   - Enforce canonicalized `Path.resolve()` containment checks against path traversal.
   - Enforce parameterized `argv` arrays (`shell=False`) and explicit timeouts on every subprocess call.
4. **Regression tests & fixture integrity**:
   - Do not modify planted-vulnerability benchmark fixtures unless explicitly requested.
   - Add a focused regression test proving the newly blocked exploit path fails closed.
   - Run `.venv/bin/ruff check --force-exclude`, `.venv/bin/pyright`, and targeted `.venv/bin/pytest`.
