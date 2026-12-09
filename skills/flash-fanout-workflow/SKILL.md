---
name: flash-fanout-workflow
description: Orchestrate Antigravity run_workflow Python fan-out jobs using model="flash_lite" or model="flash" with workspace="branch" for parallel codebase sweeps, security audits, or test generation, reserving model="pro" strictly for final synthesis.
---

# Flash Fan-Out Workflow

Multiply coding output per unit of Antigravity rolling quota by delegating embarrassingly parallel read/scan/draft subtasks to `flash_lite` or `flash` workers and reserving `pro` strictly for final synthesis and high-stakes decisions.

## When to Use
- Auditing many independent modules, benchmark fixtures, or adapter files in parallel.
- Generating targeted unit test drafts across multiple packages before running a unified `pytest` / `pyright` pass.
- Sweeping a repository for structural anti-patterns or variant bugs.

## Pattern
1. **Partition cleanly**: Group work into 3–8 disjoint slices (e.g., per module or per adapter directory) so parallel workers do not conflict.
2. **Isolate mutations**: When workers edit files, run with `workspace="branch"` (or isolated `worktrunk` branches) so merges stay deterministic.
3. **Select the cheapest capable model**:
   - `flash_lite`: mechanical sweeps, inventory extraction, doc/comment checks.
   - `flash`: targeted test drafting, focused module audits, diff triage.
   - `pro`: architectural synthesis, subtle bug root-cause analysis, final merge review.
4. **Cap output shape**: Require each worker to return a compact structured summary (file path, line number, finding, severity) so the synthesis prompt stays lean.
5. **Verify deterministically**: Run `.venv/bin/ruff`, `.venv/bin/pyright`, and `.venv/bin/pytest` locally after merging worker outputs—never trust unverified model claims.
