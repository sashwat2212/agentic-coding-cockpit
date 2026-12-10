---
name: free-second-opinion-review
description: Pipe git diffs or repomix slices from PUBLIC repos ONLY to $0 companion engines (Gemini CLI personal OAuth tier or OpenCode v2 ZDR / OpenRouter :free) for independent cross-model code reviews. NEVER run on private repos or secrets.
---

# Free Second-Opinion Review (Public Repos Only)

Get an independent cross-model review on diffs from **public open-source repositories** without spending extra quota or API credits.

## Hard Privacy Gate (Check First)
- **PUBLIC REPOS ONLY.** Verify the repository is public (check `AGENTS.md` and `git remote -v` / GitHub visibility).
- **NEVER** run this workflow on private repositories, proprietary client code, or any diff touching `.env`, credentials, tokens, or personal data.
- Strip lockfiles and generated build artifacts before piping any diff.

## Workflow
1. **Generate a clean, bounded diff**:
   ```bash
   git diff main...HEAD -- ':!uv.lock' ':!package-lock.json' ':!*_bundled/*' ':!.env*' > /tmp/review.diff
   wc -l /tmp/review.diff
   ```
2. **Option A — OpenCode v2 (`oc`)**:
   - Launch `oc` inside the public repository.
   - Run `/models` and pick a `$0` model (prefer Zero Data Retention / ZDR-tagged models).
   - Prompt it to review `/tmp/review.diff` for correctness bugs, edge cases, type/security issues, and missing tests—without rubber-stamping.
3. **Option B — Gemini CLI (`gem`, 1M-token context)**:
   ```bash
   cat /tmp/review.diff | gemini -p "Review this diff critically for bugs, regressions, edge cases, and missing tests. List concrete file:line findings only."
   ```
   For whole-repo architectural reviews on public repos, package only tracked source files with `repomix --ignore "*.lock,.env*,dist/**,node_modules/**"`.
4. **Triage findings locally**:
   - Treat every external finding as a hypothesis until verified against the code and tests.
   - Clean up `/tmp/review.diff` after review.
