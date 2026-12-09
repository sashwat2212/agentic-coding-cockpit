---
name: quota-and-context-audit
description: Audit Turn-1 context overhead, AGENTS.md size (<2 KB), .agents/rules/ triggers, active MCP count (<=2), RTK token savings (rtk gain), and Antigravity $0-overage guardrails (useG1Credits=false, effort=medium).
---

# Quota & Context Audit

Measure and tighten token burn across your terminal coding cockpit while keeping `$0` overage guardrails intact.

## Checklist
1. **Antigravity `$0`-overage settings (`~/.gemini/antigravity-cli/settings.json`)**:
   - Confirm `"useG1Credits": false` (blocks paid overage billing).
   - Confirm `"effort": "medium"` by default (use `agy-fast` for low effort, `agy-deep` for plan/high).
2. **Plugin & hook hygiene**:
   - Run `agy plugin list` and verify only coding-relevant plugins are enabled (disable non-coding kits during engineering sprints).
   - Validate `agy-coding-kit` with `agy plugin validate --strict ~/.gemini/config/plugins/agy-coding-kit`.
3. **MCP schema budget (`<= 2` active servers)**:
   - Run `agy mcp list` (and `/mcps` in OpenCode).
   - Keep active MCPs minimal (e.g., `context-mode` only); prefer lightweight CLIs (`agent-browser`, `ctx7`, `gh`, `rg`, `ast-grep`) over heavy MCP tool schemas that bloat Turn-1 context.
4. **Repo Turn-1 overhead**:
   - Check `wc -c AGENTS.md` — keep `< 2048` bytes.
   - Confirm domain rules in `.agents/rules/*.md` use `trigger: glob` or `trigger: model_decision` (reserve `trigger: always_on` strictly for security/privacy guards).
5. **RTK compression telemetry**:
   - Run `rtk gain` to inspect cumulative token savings and identify noisy commands that bypassed compression.
6. **Session context hygiene**:
   - Whenever session context climbs past ~65–70%, run `session-handoff` and then `/compact` (or start a fresh session).
