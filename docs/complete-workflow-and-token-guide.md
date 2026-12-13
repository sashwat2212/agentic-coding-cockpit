# Complete Agentic Coding Workflow, Skills, Plugins & Token Optimization Handbook

> **Purpose:** Your single, authoritative operational manual for every tool, plugin, MCP server, hook, slash command, and skill installed in your terminal coding cockpit — **how they fit together, which planner to pick when, how to start and execute any project end-to-end, and how to extract maximum coding output at \$0 extra spend beyond your single Antigravity subscription.**

---

## Table of Contents

1. [The Big Picture: How Every Layer Fits Together](#1-the-big-picture-how-every-layer-fits-together)
2. [How to Start Any Project (Greenfield vs. Existing Repo)](#2-how-to-start-any-project-greenfield-vs-existing-repo)
3. [The Planning Decision Matrix: Antigravity `/plan` vs. Superpowers vs. Compound Engineering vs. Spec-Kit](#3-the-planning-decision-matrix-antigravity-plan-vs-superpowers-vs-compound-engineering-vs-spec-kit)
4. [Complete Inventory & Usage Guide: All Plugins, Hooks, MCPs & CLIs](#4-complete-inventory--usage-guide-all-plugins-hooks-mcps--clis)
5. [Complete Skills Directory: What Every Skill Does & Exactly When to Call It](#5-complete-skills-directory-what-every-skill-does--exactly-when-to-call-it)
6. [The Max-Capacity \$0-Extra-Spend Token Optimization Playbook](#6-the-max-capacity-0-extra-spend-token-optimization-playbook)
7. [Model & Engine Routing Strategy (Antigravity Models + \$0 Companions)](#7-model--engine-routing-strategy-antigravity-models--0-companions)
8. [End-to-End Recipes for Real Engineering Scenarios](#8-end-to-end-recipes-for-real-engineering-scenarios)
9. [Weekly Maintenance & Anti-Patterns to Avoid](#9-weekly-maintenance--anti-patterns-to-avoid)

---

## 1. The Big Picture: How Every Layer Fits Together

Think of your cockpit as **5 clean layers** — you do **not** use every tool on every task. Each layer solves one specific job:

```mermaid
flowchart TD
    L1["Layer 1: Terminal Cockpit<br/>cmux (workspaces, splits, browser, Cmd+Shift+U)<br/>worktrunk (wt) · lazygit (lg) · yazi (y) · fzf · rg · ast-grep"]
    L2["Layer 2: Agent Engines ($0 Extra Spend)<br/>Primary: Antigravity CLI (agyt / agy-fast / agy-deep)<br/>Overflow & 2nd Opinion (Public Repos): OpenCode v2 (oc) + optional Gemini API"]
    L3["Layer 3: Always-On Automatic Guardrails<br/>agy-coding-kit (token-guard · rtk-rewrite · quality-gate · stop-gate-and-notify)<br/>OpenCode (rtk.ts · token-guard.ts · cmux-session · cmux-feed)<br/>context-mode MCP (SQLite FTS5 sandboxing)"]
    L4["Layer 4: Memory & Progressive Rules<br/>AGENTS.md (<2KB) · .agents/rules/*.md (glob/model_decision)<br/>Beads (.beads/ Dolt task graph) · .ai/handoff.md"]
    L5["Layer 5: On-Demand Skills & Methodologies<br/>10 Custom Coding Skills · 9 Trail of Bits Security/Python Skills<br/>Superpowers (TDD/Debug) · Compound Engineering (Toggleable) · caveman"]

    L1 --> L2 --> L3 --> L4 --> L5
```

**Core Principle:** Layers 3 and 4 work **automatically in the background** (saving tokens and catching lint/type errors without you remembering anything). Layer 5 loads **progressively on demand** — you only pull in the exact skill or planner needed for the current task.

---

## 2. How to Start Any Project (Greenfield vs. Existing Repo)

### Scenario A — Opening an Existing Project for the First Time

Run this 3-minute onboarding checklist once per repo so every future session starts lean and fast:

1. **Open a workspace in `cmux`:**
   - `Cmd + N` → `Cmd + Shift + R` → name it `<repo>-main`.
   - `cd ~/projects/<repo>`
   - Split right with `Cmd + D` and open `lg` (`lazygit`).
2. **Onboard the repo for agentic coding:**
   - Launch `agyt` in the left pane and prompt:
     > *"Use `repo-onboard` to scaffold a lean `<2 KB` `AGENTS.md`, progressive `.agents/rules/*.md` files, and `.worktreeinclude` for this repository."*
   - If the repo is **private or contains credentials/client IP**, confirm `.agents/rules/privacy-routing.md` (`trigger: always_on`) is created to enforce **Antigravity-only** execution.
3. **Initialize persistent task tracking (invisible to collaborators):**
   ```bash
   bd init --non-interactive --skip-agents --init-if-missing --stealth
   ```
   *(The `--skip-agents` flag prevents `bd` from bloating your `<2 KB` `AGENTS.md`; `--stealth` adds `.beads/` to `.git/info/exclude` so collaborators never see it.)*
4. **Trust the workspace in Antigravity:**
   Add the repo path to `trustedWorkspaces` in `~/.gemini/antigravity-cli/settings.json` (or accept the trust prompt on first launch).

---

### Scenario B — Starting a Brand-New Project from Scratch (Day 0)

Do **not** jump straight into `"build me an app"` — vague prompts burn 5x more quota in rewrites. Follow this exact 5-step sequence:

1. **Create repo & tooling skeleton:**
   ```bash
   mkdir -p ~/projects/my-new-app && cd ~/projects/my-new-app
   git init -b main
   # For Python: uv init && uv add --dev ruff pyright pytest
   # For TypeScript/React: npm create vite@latest
   ```
2. **Choose your specification depth:**
   - **Small/Medium project (1–3 days):** Launch `agyt` and run **`/grill-me`** (or invoke `superpowers` **`brainstorming`**) to lock down architecture, edge cases, data models, and non-goals *before* writing code.
   - **Large multi-milestone project (1+ week):** Run `specify init .` (GitHub **Spec-Kit**) to create a formal `Constitution → Specify → Plan → Tasks` spec, then seed tasks into Beads (`bd create "..."`).
3. **Run `repo-onboard` early:** Immediately create `<2 KB` `AGENTS.md` + `.agents/rules/*.md` + `.worktreeinclude` + `bd init --stealth` so hooks (`ruff`, `pyright`, `tsc`, `token-guard`) protect you from commit #1.
4. **Build vertically with TDD:** Start with 1 thin working end-to-end slice (`test-driven-development` + `python-strict-gate`), commit cleanly in `lg`, then fan out parallel features with `wt switch -c feat-<name>`.

---

### Scenario C — Starting Any New Feature or Bugfix Inside an Existing Project

Follow this 6-step daily loop:

```mermaid
flowchart LR
    A["1. Isolate<br/>wt switch -c feat-x"] --> B["2. Track (if >1 hr)<br/>bd create 'Task'"]
    B --> C["3. Plan First<br/>/plan or /grill-me"]
    C --> D["4. Implement<br/>agyt / /goal<br/>(hooks run auto)"]
    D --> E["5. Verify & Review<br/>lg diff · pytest · oc review"]
    E --> F["6. Ship & Clean<br/>lg commit+push · wt remove"]
```

---

## 3. The Planning Decision Matrix: Antigravity `/plan` vs. Superpowers vs. Compound Engineering vs. Spec-Kit

> **THE #1 GOLDEN RULE OF PLANNING:**  
> **NEVER stack multiple planning frameworks on the same turn.** Combining `/plan` + `superpowers:writing-plans` + `ce-plan` wastes thousands of tokens generating redundant checklists and confuses the agent. **Pick ONE lane based on task size and risk:**

| Situation | Use THIS Exact Planner | Why This Wins | What NOT to Mix With It |
| :--- | :--- | :--- | :--- |
| **Small, obvious change (<30 lines, 1–2 files)** | **No formal planner** — just run `agy-fast` (`--effort low`) and describe the exact change + test command. | Zero planning overhead; saves quota. | Skip `/plan`, `superpowers`, `ce-plan`, `Spec-Kit`. |
| **Standard feature or refactor (80% of daily coding)** | **Antigravity built-in `/plan`** *(add **`/grill-me`** first if requirements feel fuzzy)* | Lowest token overhead, natively integrated into `agy` with a structured plan artifact and approval gate before any file edits. | Do not simultaneously invoke `superpowers:writing-plans` or `ce-plan`. |
| **High-rigor feature where bugs are expensive (core math, parsers, Triton kernels, auth)** | **`superpowers` pipeline:** `brainstorming` → `writing-plans` → `test-driven-development` → `verification-before-completion` | Enforces strict **Red → Green → Refactor TDD** (refuses to write implementation without a failing test first) and forbids claiming "done" without fresh passing test output. | Do not also run `ce-plan` or `ce-work`. |
| **Stubborn / mysterious bug or flaky test** | **`superpowers:systematic-debugging`** *(or `ce-debug` if `compound-engineering` is enabled)* | Prevents random "try-and-pray" patching that burns 10 turns of quota; forces root-cause reproduction first. | Do not jump straight to `/goal` until you have a failing reproducer test. |
| **Greenfield multi-week architecture / formal team spec** | **GitHub `Spec-Kit` (`specify`)** → seed tasks into **Beads (`bd`)** | Keeps upstream product intent (`spec.md`) cleanly separated from downstream execution state (`.beads/`). | Don't use Spec-Kit for small single-PR features. |
| **End-of-PR cleanup, deep multi-angle review, or saving a hard-won lesson** | **Select `compound-engineering` skills:** `ce-simplify-code`, `ce-code-review`, `ce-optimize`, `ce-compound` | `ce-compound` turns a hard bug fix into a permanent rule/test/doc so you never pay tokens to rediscover it again. | Keep `compound-engineering` plugin **disabled** during routine coding days (`agy plugin disable compound-engineering`) so its 39 skills don't inflate Turn-1 context! |
| **Autonomous "keep going until tests pass" execution** | **Antigravity `/goal`** *(ONLY after you have a clear plan + automated tests)* | Drives edit → test → fix cycles hands-off while your hooks enforce `ruff`/`pyright`/`tsc`. | Never run `/goal` on vague requirements (it will burn quota in circles). |
| **Hardest 5% problems (deep architecture, gnarly race conditions, deep research)** | **Antigravity `/boost`** *(or `agy-deep` with `claude-opus-5-5-high` / `gemini-4-neon-high`)* | Delegates to deep multi-pass coder/investigator verification loops. | Expensive in quota — reserve strictly for the hardest 5% of tasks. |

### Quick Mental Shortcut (Remember Just 4 Rules)
1. **Fuzzy idea?** → **`/grill-me`** (interview first).
2. **Normal feature?** → **`/plan`** → approve → code in **`agyt`**.
3. **Zero-bug tolerance / TDD / weird bug?** → **`superpowers`** (`test-driven-development` or `systematic-debugging`).
4. **Tests already exist and you want hands-off completion?** → **`/goal`**.

---

## 4. Complete Inventory & Usage Guide: All Plugins, Hooks, MCPs & CLIs

### A. Installed Antigravity Plugins (`agy plugin list`)

| Plugin | Status & Cost | What It Contains | How & When to Use |
| :--- | :--- | :--- | :--- |
| **`agy-coding-kit`** | **Enabled** (Always ON, 0 skill tokens!) | **4 automatic hooks:**<br>1. `token-guard.sh` (`PreToolUse`) — blocks `uv.lock`, `package-lock.json`, `.venv`, `node_modules`, `dist`, `.env`, private keys across reads & shell bypasses.<br>2. `rtk-rewrite.sh` (`PreToolUse` `overwrite.CommandLine`) — auto-rewrites noisy dev commands via RTK (auto-allows only safe read-only/local-test commands; asks on mutating/exec flags).<br>3. `quality-gate.sh` (`PostToolUse`) — runs `$REPO_ROOT/.venv/bin/ruff --force-exclude` on edited `.py` files and `ast-grep scan` on TS/JS if `sgconfig.yml` exists.<br>4. `stop-gate-and-notify.sh` (`Stop`) — runs strict `.venv/bin/pyright` & `tsc --noEmit` (including `ui/tsconfig.json`) on modified files; loops `"continue"` on errors and fires `cmux notify` ONLY on clean completion. | **Zero manual effort — leave enabled 100% of the time.** It adds **0 skill tokens** to Turn 1 while cutting CLI tokens by 60–90% and catching bugs automatically. |
| **`superpowers`** | **Enabled** (15 skills) | Strict software-engineering discipline: `brainstorming`, `writing-plans`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `subagent-driven-development`, `requesting-code-review`, etc. | Invoke by name whenever you want strict TDD, root-cause debugging, or rigorous pre-merge verification. |
| **`compound-engineering`** | **Installed** (39 skills — **recommend disabling during routine sprints!**) | Full `ce-*` lifecycle (`ce-brainstorm`, `ce-plan`, `ce-work`, `ce-code-review`, `ce-simplify-code`, `ce-compound`, `ce-optimize`, `ce-retro`, `lfg`). | **Token Tip:** 39 skill descriptions load on Turn 1 when enabled. Run `agy plugin disable compound-engineering` for daily lean sprints, and `agy plugin enable compound-engineering` when doing deep code simplification, PR reviews, optimization benchmarks, or retros! |
| **Optional personal/content plugin** *(e.g. local writing/GTM bundle)* | **Disabled by default** | Any non-coding writing/content skills you keep locally outside coding sprints. | Toggle on only when writing (`agy plugin enable <name>`) and immediately disable after (`agy plugin disable <name>`) so they consume **0 coding tokens**. |
| **`wispr-flow`** | **Enabled** (1 MCP server) | Meetings, calendar events, and scratchpad notes MCP. | Keep if you use meeting/calendar context; run `agy plugin disable wispr-flow` during pure deep-coding weeks if you want even leaner tool schemas. |

### B. Installed MCP Servers (`agy mcp list`)

| MCP Server | Status | How to Use It for Massive Token Savings |
| :--- | :--- | :--- |
| **`context-mode`** | **Enabled** (both `agy` & `oc`) | **Never dump 5,000 lines of logs, benchmarks, or web docs into chat!** Tell the agent to run noisy scripts/fetches through `ctx_execute` or `ctx_batch` (sandboxes output into local SQLite FTS5), then query only the needed snippets via `ctx_search`. Check stats anytime with `ctx_stats` and health with `ctx_doctor`. |

### C. OpenCode v2 Auto-Loaded Plugins (`~/.config/opencode/plugins/`)
- **`rtk.ts`** — Automatic 60–90% CLI token compression inside `oc`.
- **`token-guard.ts`** — Exact TypeScript mirror of `token-guard.sh` (blocks lockfiles, `.venv`, `node_modules`, `.env`, private keys in `oc`).
- **`cmux-session.js` & `cmux-feed.js`** — Bridges `oc` turn completions and notifications directly into `cmux`'s sidebar rings (`Cmd+Shift+U`).
- **`context-mode` MCP** — Registered in `~/.config/opencode/opencode.json`.

### D. Installed Terminal CLIs (Quick Purpose Map)

| Category | Tool & Alias | Exact Purpose |
| :--- | :--- | :--- |
| **Cockpit & Isolation** | **`cmux`** · **`worktrunk` (`wt`)** · **`tmux`** | Native GPU multi-session terminal (`Cmd+Shift+U` jumps to notifying agents); 1-command isolated Git worktrees (`wt switch -c`); `tmux` reserved strictly for remote SSH. |
| **Token & Context** | **`rtk`** · **`context-mode`** · **`ctx7`** · **`agent-browser`** · **`repomix`** | Shell compression (`rtk gain`); SQLite log sandboxing; zero-MCP library docs (`ctx7 docs`); zero-MCP React/UI a11y snapshots (`agent-browser`); compressed repo slices (`repomix --compress`). |
| **Search & Code Nav** | **`ripgrep` (`rg`)** · **`ast-grep`** · **`fd`** · **`fzf`** (`Ctrl+T` / `Ctrl+R`) | Instant text search, syntax-tree structural search/audit, fast file finder, interactive fuzzy picker. |
| **Visual Terminal UX** | **`lazygit` (`lg`)** · **`yazi` (`y`)** · **`git-delta`** · **`bat`** · **`eza`** · **`zoxide`** · **`starship`** · **`direnv`** | Interactive Git TUI, terminal file explorer, syntax diffs/files, smart `cd`, prompt status, auto per-folder env vars. |
| **Memory & Specs** | **`beads` (`bd`)** · **`specify`** (Spec-Kit) | Embedded Dolt persistent task graph (`.beads/`) shared by `agyt` and `oc`; upstream Spec-Driven Development CLI. |

---

## 5. Complete Skills Directory: What Every Skill Does & Exactly When to Call It

> **How to invoke a skill:** Antigravity automatically sees all active skill descriptions and loads a skill when relevant, **or** you can trigger it explicitly by naming it in your prompt (e.g., *"Use `gpu-ml-perf-audit` on `src/loraspec/`"* or *"Run `session-handoff`"*).

### Group 1 — Your 10 Custom Coding-First Skills (`~/.agents/skills/`)

| # | Skill Name | What It Does | Exactly When to Trigger It |
| :--- | :--- | :--- | :--- |
| 1 | **`flash-fanout-workflow`** | Generates Antigravity `run_workflow` Python scripts that fan out parallel work across `flash_lite` / `flash` subagents (`workspace="branch"`) and synthesize results on `pro`. | Auditing 10+ files, scanning benchmark suites, generating tests across multiple modules, or running multi-angle code reviews at ~1/5th the quota cost. |
| 2 | **`session-handoff`** | Writes a compact, deterministic `.ai/handoff.md` checkpoint (goal, touched files, test state, next atomic step) and updates Beads (`.beads/`). | Whenever `ctx` hits **65–75%**, before running `/compact`, before closing a `cmux` workspace, or when handing a task from `agyt` to `oc`. |
| 3 | **`quota-and-context-audit`** | Audits Turn-1 context overhead, `AGENTS.md` size (`<2 KB`), `.agents/rules/` triggers, active MCP count (`<=2`), `rtk gain` savings, and `useG1Credits=false` / `effort=medium`. | Once a week, or whenever sessions feel sluggish / quota drops faster than expected. |
| 4 | **`worktree-swarm`** | Orchestrates parallel `wt` worktrees, `.worktreeinclude`, Beads task claims, and parallel `cmux` panes (capped at 2–3 active agents on 16 GB RAM). | When working on 2–3 independent features/branches simultaneously without merge conflicts. |
| 5 | **`python-strict-gate`** | Enforces `.venv/bin/ruff` + strict `.venv/bin/pyright` + targeted `pytest` via RTK before claiming completion. | Before committing any Python PR or feature in strict-typed Python repos. |
| 6 | **`gpu-ml-perf-audit`** | Audits PyTorch, `@triton.jit`, vLLM, and PEFT/LoRA code for tensor shape/stride bugs, dtype/precision stability, VRAM pressure, CPU–GPU sync stalls, and benchmark reproducibility. | Any time you touch model layers, Triton kernels, LoRA merging math, or inference serving paths. |
| 7 | **`security-diff-gate`** | Chains `ast-grep` structural scans with differential review and insecure-defaults checklists. | Before merging changes to parsers, sandbox verifiers, auth/crypto logic, or security benchmarks. |
| 8 | **`ui-verify-agent-browser`** | Drives `vercel-labs/agent-browser` (accessibility-tree snapshots + `@e` refs) to verify React/Vite/Tailwind flows with zero Playwright MCP schema bloat. | After editing frontend components or API-to-UI flows instead of loading heavy Playwright DOM dumps. |
| 9 | **`free-second-opinion-review`** | Pipes `git diff` or `repomix` slices from **PUBLIC repos ONLY** to \$0 companion engines (`oc` ZDR free models / OpenRouter `:free`) for independent cross-model review. | Before opening a PR on a public repo — catches single-model blindspots at \$0 Antigravity quota. *(NEVER run on private repos or secrets!)* |
| 10 | **`repo-onboard`** | Scaffolds `<2 KB` `AGENTS.md`, progressive `.agents/rules/*.md`, `.worktreeinclude`, and `bd init --stealth`. | First 3 minutes in any new or unconfigured repository. |

---

### Group 2 — Prose & Output Compression (`~/.agents/skills/caveman`)

| Skill Name | What It Does | When to Use / Avoid |
| :--- | :--- | :--- |
| **`caveman`** | Cuts verbose agent conversational prose by **65–75%** (ultra-terse technical replies). | **Use** during high-tempo coding/debugging sprints to slash output tokens (which are re-billed as input on every subsequent turn!). **Turn OFF** when writing nuanced architecture specs, docs, or security reports where subtlety matters. |

---

### Group 3 — 9 Retained Trail of Bits Security & Python Skills (`~/.agents/skills/`)

Curated specifically for Python engineering, SARIF reporting, and vulnerability/verifier auditing (without the ~90 irrelevant blockchain/C++/malware skills):

| Skill Name | Purpose | Best Use Case |
| :--- | :--- | :--- |
| **`audit-context-building`** | Deep function-by-function assumption/invariant mapping *before* bug hunting. | First pass on unfamiliar security-sensitive modules. |
| **`differential-review`** | Git-diff & `git blame` security audit with blast-radius caller counting and missing-test detection. | Reviewing security-sensitive PRs and commits. |
| **`variant-analysis`** | Generalizes **one known bug** into a codebase-wide hunt for every sibling instance. | Immediately after finding any bug or vulnerability ("where else does this pattern exist?"). |
| **`fp-check`** | Rigorously verifies suspected vulnerabilities into `TRUE POSITIVE` vs. `FALSE POSITIVE` with evidence. | Validating scanner/verifier alerts before acting on them. |
| **`sharp-edges`** | Identifies footgun APIs, misuse-prone configs, and non-secure-by-default designs. | Designing CLI flags, config schemas, verifier APIs, or auth wrappers. |
| **`semgrep`** | Detects languages, builds a Semgrep scan plan, runs batched scans, and outputs SARIF. | Full static-analysis security sweep across a repo. |
| **`sarif-parsing`** | Filters, deduplicates, aggregates, and converts SARIF static-analysis reports. | Working with SARIF outputs from Semgrep, CodeQL, or custom auditors. |
| **`supply-chain-risk-auditor`** | Audits lockfiles/dependencies for advisories, abandoned upstreams, and install-time scripts. | Before adopting new dependencies or releasing packages. |
| **`modern-python`** | Best-practice `uv`, `ruff`, `ty`/strict typing project setup. | Bootstrapping or modernizing Python projects and scripts. |

---

### Group 4 — Superpowers Engineering Discipline Skills (15 Skills, Always Available)

Use these individually or as a disciplined chain:
- **Planning & Design:** `brainstorming` (explore requirements before coding), `writing-plans` (step-by-step spec), `using-git-worktrees` (isolated branch workspace).
- **Execution:** `test-driven-development` (strict Red-Green-Refactor), `executing-plans` (inline execution), `subagent-driven-development` / `dispatching-parallel-agents` (2+ independent tasks).
- **Debugging & Verification:** `systematic-debugging` (root-cause first, no guessing), `verification-before-completion` (fresh command proof before claiming fixed/done).
- **Review & Landing:** `requesting-code-review`, `receiving-code-review` (verify feedback technically instead of blind agreement), `finishing-a-development-branch` (clean merge/PR/cleanup).
- **Meta:** `writing-skills` (authoring/testing new `SKILL.md` files), `diagnosing-superpowers` (postmortem when a session went sideways).

---

### Group 5 — Compound Engineering (`ce-*`) Skills *(Enable On Demand!)*

Highest-value skills to use when you run `agy plugin enable compound-engineering`:
- **`ce-compound`** — Captures a solved bug/wrong assumption in its cheapest durable form (test, lint rule, or repo learning) so you never pay to debug it twice.
- **`ce-simplify-code`** — Simplifies freshly written code and prunes low-value tests/comments *before* review.
- **`ce-code-review`** — Deep pre-PR diff review for bugs, regressions, and standards.
- **`ce-optimize`** — Measured benchmark-driven optimization loop (attribute cost → score variants → keep winners).
- **`ce-commit` / `ce-commit-push-pr`** — Clean value-communicating commits and PR bodies.
- **`ce-retro`** — Audits past agent sessions to eliminate recurring repo papercuts.
- **`lfg`** — Hands-off autonomous end-to-end delivery (only when you explicitly want zero stops).

---

### Group 6 — Antigravity Built-In Slash Commands & Power Tools

| Slash Command / Tool | What It Does | Quota Impact |
| :--- | :--- | :--- |
| **`/plan`** | Think and draft a structured approval plan before touching code. | **Saves quota** (prevents wrong edits) |
| **`/grill-me`** | Interactive interview resolving design/scope ambiguities upfront. | **Huge quota saver** |
| **`/compact`** | Compresses conversation history mid-session to reclaim context. | **Saves quota** (cuts per-turn input size) |
| **`/effort low\|medium\|high`** | Live reasoning-token throttle inside `agy`. | **30–60% output savings** |
| **`/goal`** | Autonomous edit-test-verify loop until objective passes. | Medium (use only with clear tests!) |
| **`/learn`** | Persists a correction or solved setup as a durable rule/skill. | **Compounds future savings** |
| **`/schedule`** | Sets one-shot timers or recurring cron jobs / daily nudges. | Low |
| **`/boost`** | Multi-pass deep coding/research delegation with verification. | **High** (save for hardest 5% tasks) |
| **`/teamwork`** / **`/swarm`** | Multi-agent parallel swarm collaboration. | **Very High** (rare mega-refactors only) |
| **`run_workflow`** | Python orchestration script (`flash_lite`/`flash` parallel workers + `pro` synthesis). | **Best quota multiplier in Antigravity!** |

---

## 6. The Max-Capacity \$0-Extra-Spend Token Optimization Playbook

Every single token you burn comes from **one of 6 buckets**. Here is the exact checklist to squeeze **3x–5x more real coding** out of your single Antigravity subscription (`"useG1Credits": false`) + \$0 companions:

### Bucket 1 — Slash Turn-1 Fixed Overhead (Paid on EVERY Single Turn!)
Every extra 1,000 tokens in your system prompt/rules/MCPs gets re-billed **on every single turn of a 30-turn session** (= 30,000 wasted tokens!).
- [ ] **Keep non-coding skill plugins disabled during coding** (e.g. `agy plugin disable <writing-plugin>` — saves Turn-1 skill descriptions).
- [ ] **Toggle `compound-engineering` off during routine sprints:** `agy plugin disable compound-engineering` (saves **39** skill descriptions per turn! Re-enable only for `ce-compound`, `ce-optimize`, `ce-simplify-code`, or `ce-retro`).
- [ ] **Keep `AGENTS.md` strictly `<2 KB`** — move language/framework rules into `.agents/rules/*.md` with `trigger: glob` (e.g., `globs: "**/*.py, **/pyproject.toml"`) or `trigger: model_decision` so React rules never load when editing Python.
- [ ] **Keep active raw MCP servers `<= 2`** (`context-mode` + optionally `wispr-flow`). Use CLIs (`ctx7`, `agent-browser`, `gh`, `ast-grep`, `bd`) instead of adding GitHub/Playwright/Postgres MCPs — avoids 15k–50k upfront JSON schema tokens.

### Bucket 2 — Crush Tool Output Bloat (60–98% Reduction)
- [ ] **RTK runs automatically** via `rtk-rewrite.sh` (`agy`) and `rtk.ts` (`oc`) — check real savings weekly with `rtk gain`.
- [ ] **Use `context-mode` (`ctx_execute` / `ctx_batch` / `ctx_search`)** for ANY verbose command (full `pytest` suites, PyTorch training/eval logs, benchmark dumps, web doc fetches). Never paste 500 lines of stack traces into chat!
- [ ] **Let `token-guard` block bloat reads** (`uv.lock`, `package-lock.json`, `.venv/`, `node_modules/`, `dist/`). Always inspect `pyproject.toml` or `package.json` instead.
- [ ] **Never ask an agent to "read the whole codebase":** Use `rg`, `ast-grep`, or `repomix --compress` to feed only the relevant files/symbols, and request line ranges on large files.
- [ ] **Use `ctx7 docs <library> <topic>`** instead of letting the agent scrape web pages or grep inside `.venv/`.

### Bucket 3 — Eliminate Reasoning & Prose Waste (30–75% Output Savings)
Output tokens (including hidden reasoning/thinking tokens) consume dramatically more quota than cached input tokens:
- [ ] **Default to `effort: medium`** (`agyt`).
- [ ] **Drop to `agy-fast` (`--effort low`)** or `/effort low` for: unit tests, docstrings, type-hint fixes, formatting, small 1–2 file edits, and config tweaks.
- [ ] **Escalate to `high` / `xhigh` / `/boost` ONLY** for: tricky architecture decisions, CUDA/Triton kernel math, subtle concurrency bugs, or deep security root-cause audits.
- [ ] **Invoke `caveman`** during fast back-and-forth coding loops to strip 65–75% of conversational filler.

### Bucket 4 — Master Context Hygiene & Prompt Cache Stability
Watch your bottom-right `agy` HUD (`ctx %` and `quota %(reset)`):
- [ ] **Never mix unrelated tasks in one long session.** Finishing Feature A and immediately asking for unrelated Feature B forces every Feature B turn to re-read 60k tokens of Feature A history!
- [ ] **The 65% Context Rule:** Once `ctx` crosses **65–75%**, prompt *"Run `session-handoff`"* → then run **`/compact`** (or start a fresh `agyt` session pointing at `.ai/handoff.md`).
- [ ] **Batch related details into 1 sharp prompt** instead of 6 micro-prompts (*"fix X, run Y, update Z"* in one turn costs 1 prefix pass instead of 6!).
- [ ] **Don't toggle MCPs/plugins mid-session** — changing the prefix invalidates the prompt cache and forces a full uncached re-read.

### Bucket 5 — Multiply Quota via Tiered Subagents (`run_workflow`)
Instead of making a frontier model read 25 files sequentially in your main thread:
- [ ] Use **`flash-fanout-workflow`** (`run_workflow`): fan out file reading, vulnerability checks, or test drafting across parallel `model="flash_lite"` or `model="flash"` workers (`workspace="branch"`), and pass ONLY their concise JSON summaries to a single `model="pro"` synthesis step!

### Bucket 6 — Offload Overflow & Reviews to \$0 External Capacity
- [ ] When your `agy` HUD shows **`<25%` quota remaining**, shift public-repo boilerplate, unit tests, lint cleanup, and PR second-opinion reviews to **`oc`** (OpenCode v2 \$0 Console models — check ZDR tags via `/models`!).
- [ ] Optional **\$0 BYOK overflow keys** (no credit card required — store in `~/.zshrc.local`, **public repos only!**):
  - **OpenRouter `:free`** (`OPENROUTER_API_KEY`): 20 RPM, 50 RPD free (`openrouter/free` + rotating coding models)
  - **NVIDIA NIM** (`NVIDIA_API_KEY`): ~40 RPM soft cap
  - **Groq** (`GROQ_API_KEY`): 30 RPM, 1,000 RPD (great for fast single-file edits & commit messages)
  - **Cerebras** (`CEREBRAS_API_KEY`): ultra-fast small-context codegen
  - **Google AI Studio** (`GEMINI_API_KEY`): free tier for `gemini` CLI Option 2 (API key auth)

---

## 7. Model & Engine Routing Strategy (Antigravity Models + \$0 Companions)

### Inside Your Single Antigravity Subscription (`agy models`)

| Workload Tier | Recommended `agy` Model / Alias | Quota Burn | Use For |
| :--- | :--- | :--- | :--- |
| **Tier 1 — Ultra-Lean** | `agy-fast` / `gemini-4-carbon-low` / `claude-sonnet-5-5-low` | Lowest | Tests, docstrings, simple refactors, config edits, formatting |
| **Tier 2 — Daily Driver** | `agyt` (`medium`) / `claude-sonnet-5-5-medium` / `gemini-4-carbon-medium` | Balanced | 80% of daily multi-file feature coding & bug fixes |
| **Tier 3 — Heavy Reasoning** | `agy-deep` (`high`) / `claude-opus-5-5-high` / `gemini-4-neon-high` | High | Complex architecture, Triton/PyTorch kernels, hard security bugs |
| **Tier 4 — Parallel Sweeps** | `run_workflow` (`flash_lite`/`flash` workers → `pro` synth) | Very Efficient | Multi-file audits, benchmark scans, batch test generation |
| **Cross-Model Check (Inside `agy`!)** | Implement with **Claude Sonnet 5.5**, review `git diff` with **Gemini 4 Neon** (or vice versa) | Balanced | Catches single-model blindspots even on **private repos**! |

### Privacy Routing Boundary (Non-Negotiable!)

| Repository Type | Allowed Engines | Strictly Forbidden |
| :--- | :--- | :--- |
| **Public Open-Source Repos** (no `.env` / secrets) | `agyt`, `oc` (ZDR & free models), optional `gemini` API / OpenRouter `:free` / NIM / Groq | Never pass `.env`, keys, or tokens |
| **Private Repos / Personal Data / Client NDA Work** | **`agyt` (Antigravity) ONLY** *(and strictly ZDR-verified models if ever using `oc`)* | **NEVER** use non-ZDR `:free` endpoints, personal Gemini API free tier, Groq, or NIM |

---

## 8. End-to-End Recipes for Real Engineering Scenarios

### Recipe 1 — Building a New Feature on a Python + React Repo
1. In `cmux` Workspace 2: `wt switch -c feat-new-endpoint`
2. Launch `agyt` → **`/plan`**: *"Design endpoint X and matching UI widget. Keep backend strictly typed for `pyright` strict."*
3. Review plan → approve → let `agyt` implement *(hooks automatically run RTK, `token-guard`, `.venv/bin/ruff`, and `.venv/bin/pyright` + `ui/` `tsc`)*.
4. Verify UI without Playwright MCP bloat: *"Use `ui-verify-agent-browser` against `http://localhost:5173`."* (Preview visually in `cmux` with `Cmd + Shift + L`.)
5. Public repo bonus check: in a quick split, run `oc` with `free-second-opinion-review` on `git diff main`.
6. Review lines in `lg` (`2` → `↑`/`↓`), stage (`Space`), commit (`c`), push (`Shift+P`), clean up (`wt switch main && wt remove feat-new-endpoint`).

### Recipe 2 — Debugging a Stubborn Failure Without Burning Quota
1. Launch `agyt` (medium effort) and invoke **`superpowers:systematic-debugging`**:
   > *"Use `systematic-debugging`: reproduce failure X with a minimal `pytest` case before proposing any fix."*
2. If logs are huge, tell `agyt` to execute the test inside **`context-mode`** (`ctx_execute`) and query only the failure trace.
3. Only after the root cause is verified, apply the minimal patch, confirm green tests (`python-strict-gate`), and if it was a subtle trap, enable `compound-engineering` briefly to run **`ce-compound`** so the lesson becomes a permanent test or rule!

### Recipe 3 — Auditing a Security-Sensitive Module or Benchmark Suite
1. Use **`audit-context-building`** first to map assumptions and trust boundaries.
2. Run **`security-diff-gate`** (`ast-grep` structural rules + `differential-review` + `sharp-edges`).
3. If scanning 10+ files/benchmarks, use **`flash-fanout-workflow`** (`run_workflow` on `flash` workers + `pro` synthesis).
4. Validate any suspected finding with **`fp-check`** (eliminates false positives), and hunt for sibling bugs with **`variant-analysis`**.

### Recipe 4 — Working in Parallel Across 2–3 `cmux` Workspaces (Max Personal Velocity)
1. **WS1 (`main`):** Start a deep `/plan` or `agyt` feature task.
2. **WS2 (`wt switch -c feat-tests`):** Immediately `Cmd + 2` and launch `agy-fast` or `oc` (public repo) to write unit tests on another branch while WS1 thinks.
3. **WS3 (Repo #2):** `Cmd + 3` for a quick audit or second repo.
4. **Never watch spinners:** Whenever a background workspace finishes and its sidebar ring pulses blue, hit **`Cmd + Shift + U`** to teleport straight to it!

---

## 9. Weekly Maintenance & Anti-Patterns to Avoid

### 5-Minute Friday Checkup
```bash
rtk gain                                  # Check real CLI token savings %
agy plugin list                           # Confirm optional non-coding plugins (and compound-engineering if lean) are disabled
agy mcp list                              # Confirm <= 2 active MCPs (context-mode active)
cd ~/projects/agentic-coding-cockpit && bash tests/verify-hooks.sh
```
And once a week inside `agyt`, prompt: *"Run `quota-and-context-audit`."*

### Top 7 Token-Burning Anti-Patterns to Never Do
1. **Stacking planners** (`/plan` + `superpowers:writing-plans` + `ce-plan` in the same session).
2. **Leaving heavy optional plugins (`compound-engineering`'s 39 skills + non-coding writing plugins) enabled** during routine coding days.
3. **Running `high`/`xhigh` effort or `/boost`** on trivial boilerplate, formatting, or single-file unit tests.
4. **Dragging one 80k-token session across 3 unrelated features** instead of `session-handoff` + fresh `agyt`.
5. **Pasting huge terminal logs or asking agents to read `uv.lock` / `.venv/`** instead of using `context-mode` and `rtk`.
6. **Running `/goal` before writing a clear spec/test** (causes expensive aimless loops).
7. **Editing the same folder/branch from two `cmux` tabs simultaneously** (always use `wt switch -c <branch>` for parallel sessions!).
