---
name: worktree-swarm
description: Orchestrate parallel git worktrees with worktrunk (wt), .worktreeinclude, Beads (bd) task claims, and parallel cmux workspaces (capped to 2-3 active agents on 16 GB RAM).
---

# Worktree Swarm (Parallel Multi-Agent Development)

Run 2–3 isolated coding agents in parallel inside `cmux` without branch collisions, file overwrites, or memory thrashing.

## Golden Rules
1. **1 `cmux` Workspace = 1 Separate Repo OR 1 Separate `worktrunk` Branch.** Never run two editing agents in the same working directory.
2. **Cap concurrency to 2–3 active agents on 16 GB RAM** (especially when running `pyright`, `pytest`, Vite, or headless browsers).
3. **Claim disjoint tasks** via Beads (`bd ready`) so parallel branches do not touch the same files.

## Workflow
1. **Create an isolated worktree in a dedicated `cmux` workspace (`Cmd + N`)**:
   ```bash
   wt switch -c feat-<short-name>
   ```
   `worktrunk` creates a sibling worktree folder, checks out the new branch, copies untracked files listed in `.worktreeinclude` (such as `.env`), and switches your shell into it.
2. **Split your cockpit layout**:
   - Left pane: `agyt` (or `oc` on public repos).
   - Right pane (`Cmd + D`): `lg` (`lazygit`) for live diff inspection and surgical staging.
3. **Jump on completion, don't babysit**:
   - Switch to another workspace (`Cmd + 1` / `Cmd + 2` / `Cmd + 3`) while the first agent runs.
   - When `stop-gate-and-notify.sh` fires the blue `cmux` notification ring, press **`Cmd + Shift + U`** to jump straight to the finished agent.
4. **Verify, merge, and clean up**:
   - Inspect the full diff in `lg`, confirm tests/typechecks pass, commit/push, then clean up:
   ```bash
   wt switch main
   wt remove feat-<short-name>
   ```
