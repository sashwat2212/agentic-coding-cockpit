---
name: session-handoff
description: Write a deterministic, compact .ai/handoff.md checkpoint and update Beads (.beads/) state before running /compact, switching cmux workspaces, or handing off between agy, opencode, and gemini.
---

# Session Handoff

Preserve exact engineering state across context compactions (`/compact`) or tool handoffs (`agyt` <-> `oc` <-> `gem`) without carrying stale transcript bloat.

## When to Run
- Session context indicator reaches ~65–75%.
- Switching from Antigravity CLI (`agyt`) to OpenCode (`oc`) or starting a fresh `cmux` workspace.
- Pausing a multi-step feature mid-flight.

## Procedure
1. **Capture ground truth from git & tests** (never rely on memory):
   - Current branch and worktree (`git branch --show-current`, `git status -sb`).
   - Files modified and verified vs still dirty.
   - Exact last test/lint/typecheck command run and its exit status.
2. **Write a compact `.ai/handoff.md` (< 80 lines)** (ensure `.ai/` is gitignored):
   - **Goal**: 1–2 sentences on the exact objective and acceptance criteria.
   - **Done**: Concrete commits/files completed and verified.
   - **In Progress / Open**: Exact file paths, line numbers, and remaining blockers.
   - **Next 3 Commands**: Exact commands to resume and verify.
   - **Do Not Repeat**: Dead-end approaches already ruled out.
3. **Sync Beads task state** (if `.beads/` exists):
   - Update task status (`bd list` / `bd ready`) so the next agent sees accurate work items.
4. **Compact or switch**:
   - Run `/compact` in `agyt`, or open the new session and instruct it to read `.ai/handoff.md` first.
