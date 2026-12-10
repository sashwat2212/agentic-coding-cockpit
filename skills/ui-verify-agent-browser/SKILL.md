---
name: ui-verify-agent-browser
description: Drive vercel-labs/agent-browser CLI (accessibility-tree snapshots and @e refs) to verify React/Vite/Tailwind UI flows with zero Playwright MCP schema bloat.
---

# UI Verification with `agent-browser`

Verify frontend flows in `cmux` using the lightweight `agent-browser` CLI (accessibility-tree snapshots + `@e` element refs) instead of loading heavy Playwright MCP schemas into every turn.

## Prerequisites
- `agent-browser` installed globally (`npm install -g agent-browser`).
- Local dev or preview server running in a split pane (e.g., `npm run dev` on `http://127.0.0.1:5173` or `npm run preview` on `http://127.0.0.1:4173`).

## Verification Loop
1. **Typecheck first**:
   ```bash
   cd ui && npx tsc --noEmit
   ```
2. **Open the page and inspect interactive refs**:
   ```bash
   agent-browser open http://127.0.0.1:5173
   agent-browser snapshot -i
   ```
   `snapshot -i` returns a compact accessibility tree with deterministic element handles (`@e1`, `@e2`, ...), using a fraction of the tokens of raw DOM dumps or base64 screenshots.
3. **Exercise the flow via `@e` refs**:
   ```bash
   agent-browser click @e4
   agent-browser fill @e7 "sample input"
   agent-browser snapshot -i
   ```
4. **Check console / runtime errors**:
   - Inspect console errors and failed network requests (`agent-browser console` / `agent-browser errors` if available) and verify expected UI state transitions.
5. **Clean up**:
   - Close the headless session (`agent-browser close`) when finished so background Chromium processes do not eat RAM.
