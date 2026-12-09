---
name: repo-onboard
description: Onboard any repository with a lean (<2 KB) AGENTS.md, Antigravity-native progressive .agents/rules/*.md (trigger glob / model_decision / always_on privacy guards), .worktreeinclude for worktrunk, and Beads (bd init) shared task graph.
---

# Repository Onboarding

Bootstrap any codebase for low-token, multi-agent terminal coding in under 5 minutes.

## Steps
1. **Create a lean `AGENTS.md` (< 2 KB)**:
   - One-line project summary and explicit visibility (`PUBLIC` or `PRIVATE`).
   - Top-level directory map (3–6 bullets).
   - Canonical lint, typecheck, test, and build commands.
   - Hard invariants (blocked lockfiles/trees, platform constraints).
   - Reference `.agents/rules/` and `.beads/`.
2. **Add progressive `.agents/rules/*.md`**:
   - Use `trigger: glob` for language-specific rules (`python-strict.md` on `**/*.py`, `ui-react.md` on `ui/**/*.ts, ui/**/*.tsx`).
   - Use `trigger: model_decision` with a narrow `description` for specialized domains (e.g., Triton/CUDA kernels, security verifiers).
   - For **PRIVATE** repositories, add `.agents/rules/privacy-routing.md` with `trigger: always_on` blocking non-ZDR free tiers and secret ingestion.
3. **Configure parallel worktrees (`.worktreeinclude`)**:
   - List untracked local config files that `worktrunk` (`wt switch -c <branch>`) should copy into new worktrees (e.g., `.env`, `.env.local`).
   - Verify `.env` and `.env.local` remain in `.gitignore`.
4. **Initialize Beads shared task graph (optional)**:
   - Run `bd init` so `agy`, `oc`, and `gem` share persistent task state across sessions.
   - Ensure `.beads/` is gitignored if you keep task graphs local.
5. **Verify Turn-1 size**:
   - Confirm `wc -c AGENTS.md` is strictly `< 2048` bytes.
