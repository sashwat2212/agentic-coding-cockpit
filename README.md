# agentic-coding-cockpit

A portable, `$0`-overage terminal cockpit for multi-agent software engineering on macOS. Combines **`cmux`**, **Antigravity CLI (`agy`)**, **OpenCode v2 (`oc`)**, **RTK command compression**, **`token-guard` bloat/secret firewalls**, **worktree parallelism (`worktrunk`)**, and **automated lint/typecheck stop gates** into one reproducible setup.

## Architecture

```mermaid
flowchart TB
    subgraph Cockpit["cmux Multi-Session Terminal Cockpit"]
        WS1["WS1: main repo<br/>agyt + lazygit"]
        WS2["WS2: wt switch -c feat-x<br/>agyt + lazygit"]
        WS3["WS3: public repo overflow<br/>oc ($0 ZDR) + lazygit"]
    end

    subgraph Hooks["agy-coding-kit Plugin Hooks (Zero Extra Spend)"]
        TG["PreToolUse: token-guard.sh<br/>Blocks lockfiles, .venv, node_modules, .env, keys"]
        RTK["PreToolUse: rtk-rewrite.sh<br/>Compresses output; auto-allows read-only only"]
        QG["PostToolUse: quality-gate.sh<br/>Workspace-aware ruff + ast-grep"]
        SG["Stop: stop-gate-and-notify.sh<br/>Strict pyright + tsc --noEmit + cmux notify"]
    end

    subgraph Shared["Shared State & Knowledge"]
        Skills["~/.agents/skills/<br/>10 Custom Coding Skills"]
        Rules["AGENTS.md (<2 KB) +<br/>.agents/rules/*.md"]
        Beads[".beads/ Task Graph<br/>& .ai/handoff.md"]
    end

    WS1 --> Hooks
    WS2 --> Hooks
    WS3 -->|"token-guard.ts + context-mode"| Shared
    Hooks --> Shared
    SG -->|"Blue ring -> Cmd+Shift+U"| Cockpit
```

## The 9-Layer `$0` Token Stack

| Layer | Component | Purpose |
| :--- | :--- | :--- |
| **1. Multiplexer** | `cmux` | Workspace cards, split panes, embedded browser, and `Cmd+Shift+U` jump-to-finished notifications |
| **2. Primary Engine** | Antigravity CLI (`agyt`, `agy-fast`, `agy-deep`) | Sandboxed coding with `"useG1Credits": false` (hard `$0` overage lock) and `"effort": "medium"` |
| **3. Overflow & Review** | OpenCode v2 (`oc`) + Gemini CLI (`gem`) | `$0` second-opinion reviews and quota overflow strictly on **public** repos |
| **4. Bloat & Secret Firewall** | `token-guard.sh` + `token-guard.ts` | Blocks `uv.lock`, `package-lock.json`, `.venv/`, `node_modules/`, `*.min.js`, `.env*`, and private keys while permitting `.env.example` and safe `git status`/`rg` queries |
| **5. Output Compression** | `rtk-rewrite.sh` (`rtk`) | Compresses noisy CLI output while enforcing permission safety (mutating/chained commands require explicit `ask`) |
| **6. Live Quality Gates** | `quality-gate.sh` (`ruff`, `ast-grep`) | Immediate post-edit diagnostics scoped to the target repo's `.venv/bin/ruff` and `sgconfig.yml` |
| **7. Strict Stop Gates** | `stop-gate-and-notify.sh` (`pyright`, `tsc`) | Blocks premature completion when modified Python/TS files have strict type errors; fires `cmux notify` only on clean stop |
| **8. Progressive Context** | Lean `AGENTS.md` (<2 KB) + `.agents/rules/` + 10 skills | Keeps Turn-1 context minimal by loading domain rules via `glob` / `model_decision` triggers |
| **9. Parallel State** | `worktrunk` (`wt`) + `beads` (`bd`) + `lazygit` (`lg`) | Isolated branch worktrees with `.worktreeinclude`, shared task graphs, and 1-keystroke diff review |

## Quickstart

```bash
git clone https://github.com/sashwat2212/agentic-coding-cockpit.git ~/projects/agentic-coding-cockpit
cd ~/projects/agentic-coding-cockpit

# Preview everything first
./scripts/install.sh --dry-run

# Full install: Homebrew/npm stack, upstream skill packs, agy-coding-kit plugin, 10 custom skills, and configs
./scripts/install.sh

# Offline / local-only install (skip Homebrew, npm, and upstream clones)
./scripts/install.sh --skip-packages
```

Then source the shell aliases in `~/.zshrc`:

```zsh
source "$HOME/projects/agentic-coding-cockpit/config/shell/zshrc.snippet"
```

Drop any optional `$0` BYOK overflow API keys in `~/.zshrc.local` (gitignored and never committed).

## Repository Layout

- `plugins/agy-coding-kit/` — Antigravity plugin (`plugin.json`, `hooks.json`, and 4 hardened bash hook scripts).
- `skills/` — 10 custom coding skills installed to `~/.agents/skills/`.
- `config/`:
  - `antigravity/skills.json` — Skill search path registration.
  - `antigravity-cli/settings.template.json` — Safe `$0`-overage settings template (`useG1Credits: false`, `effort: medium`, `trustedWorkspaces: ["~/projects"]`).
  - `opencode/opencode.json` & `opencode/plugins/token-guard.ts` — OpenCode v2 config (`context-mode` MCP) and dual-shape TypeScript firewall mirroring `token-guard.sh`.
  - `shell/zshrc.snippet` — Terminal UX (`starship`, `zoxide`, `fzf`, `eza`, `bat`, `lazygit`, `yazi`, `worktrunk`) and `$0` agent profiles.
  - `templates/` — Starter `AGENTS.template.md`, `.worktreeinclude`, and progressive `.agents/rules/` (`python-strict.md`, `ui-react.md`, `privacy-routing.md`).
- `docs/terminal-mastery-guide.md` — Beginner-to-power-user `cmux` / `agy` / `lg` / `wt` field manual and 7-day drill plan.
- `docs/complete-workflow-and-token-guide.md` — Complete operational handbook: every plugin, MCP, CLI, and skill, the planning decision matrix (`/plan` vs. Superpowers vs. Compound Engineering vs. Spec-Kit), and the `$0`-extra-spend token optimization playbook.
- `scripts/install.sh` — Idempotent installer (`--dry-run`, `--skip-packages`, `--skip-upstream`, `--link`, `--force`).
- `tests/verify-hooks.sh` — Self-contained verification suite for hooks, bash/zsh syntax, JSON configs, OpenCode `token-guard.ts` parity, and installer idempotency.

## Custom Skill Inventory (`skills/`)

| Skill | Purpose |
| :--- | :--- |
| `flash-fanout-workflow` | Parallel `flash_lite`/`flash` fan-out sweeps with `pro` reserved for synthesis |
| `free-second-opinion-review` | `$0` cross-model diff reviews via OpenCode ZDR / Gemini CLI (**public repos only**) |
| `gpu-ml-perf-audit` | PyTorch, `@triton.jit`, vLLM, and PEFT/LoRA numerical/VRAM/sync audit checklist |
| `python-strict-gate` | Workspace-local `.venv/bin/ruff`, strict `.venv/bin/pyright`, and targeted `pytest` |
| `quota-and-context-audit` | Turn-1 context overhead, MCP budget (`<= 2`), `rtk gain`, and `$0`-overage audit |
| `repo-onboard` | Bootstrap any repo with `<2 KB` `AGENTS.md`, progressive `.agents/rules/`, `.worktreeinclude`, and `bd init` |
| `security-diff-gate` | `ast-grep` structural scans, sibling variant analysis, and fail-closed verification |
| `session-handoff` | Compact `.ai/handoff.md` checkpoint + Beads sync before `/compact` or tool switches |
| `ui-verify-agent-browser` | Lightweight `agent-browser` (`snapshot -i`, `@e` refs) UI verification with zero Playwright MCP bloat |
| `worktree-swarm` | Parallel `worktrunk` branches + `cmux` workspaces capped cleanly for 16 GB hosts |

Third-party skill/plugin suites (`trailofbits/skills`, `caveman`, `superpowers`, `compound-engineering`) are intentionally **not** vendored here; `./scripts/install.sh` installs them directly from their upstream repositories (pass `--skip-upstream` to opt out).

## Verification

Run the local test suite and strict plugin validator anytime:

```bash
bash tests/verify-hooks.sh
agy plugin validate --strict plugins/agy-coding-kit
```

## Privacy & Safety Philosophy

1. **Zero secrets in model context:** `token-guard.sh` and `token-guard.ts` block `.env*` (except `.env.example`/`.sample`/`.template`), private keys (`*.pem`, `*.key`, `id_ed25519`), and inline script reads (`python3 -c 'open(".env")'`, `cat<.env`).
2. **Strict public vs. private routing:** Non-ZDR `$0` companion tiers (`gem`, `:free` OpenRouter models) are for **public** repositories only. Private repos should include `config/templates/rules/privacy-routing.md` (`trigger: always_on`).
3. **Permission-safe rewrites:** `rtk-rewrite.sh` auto-allows only strictly read-only/local lint commands; mutating flags (`git branch -D`, `ruff --fix`, `find -delete`, chained commands) are explicitly downgraded to `ask`.
4. **Hard `$0` overage cap:** `"useG1Credits": false` ensures rolling quota limits pause or route to overflow rather than silently incurring overage charges.

## License

MIT — Copyright (c) 2026 Sashwat Sinha. See [LICENSE](LICENSE).
