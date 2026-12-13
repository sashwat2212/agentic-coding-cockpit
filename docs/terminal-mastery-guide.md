# Terminal Agentic Coding — Complete Beginner-to-Power-User Field Manual & 7-Day Learning Plan

Keep this guide open beside **`cmux`** for your first week. Every single keystroke, arrow key, command, and workflow step is written assuming **zero prior terminal-multiplexer experience** and mapped directly to a 3-pane cockpit layout.

---

## Part 1 — Decoding the Cockpit Layout

Look at your `cmux` window from left to right — the standard layout for multi-session terminal coding:

```mermaid
flowchart LR
    Sidebar["1. Left Sidebar (cmux Workspaces)<br/>WS1: active blue card + ports<br/>WS2 & WS3: background sessions"]
    LeftPane["2. Middle Pane (Antigravity CLI)<br/>accept-edits · medium effort<br/>Bottom-right HUD: ctx % · rolling quota"]
    RightPane["3. Right Pane (lazygit / lg)<br/>[1] Status · [2] Files · [3] Branches<br/>[4] Commits · [5] Stash · [0] Patch"]

    Sidebar --> LeftPane
    LeftPane <-->|"Agent edits files -> you review live diffs"| RightPane
```

### 3 Important Signals to Watch
1. **Bottom-right HUD (`ctx % · accept-edits · medium · rolling quota`):**
   - `ctx %` = how full the session's context window is. When it climbs past **65–75%**, run **`session-handoff`** then **`/compact`** (or start fresh) so the agent stays sharp.
   - `accept-edits` = file edits are auto-approved; shell commands still respect your sandbox and hook policy. Press **`Shift+Tab`** anytime to cycle between `plan` (read-only), `accept-edits`, and `auto`.
   - Rolling quota = percentage of your current Antigravity quota remaining before reset. Because `"useG1Credits": false` is locked in `~/.gemini/antigravity-cli/settings.json`, you will **never** be charged extra. When remaining quota dips below ~25%, switch routine tasks to `agy-fast` (`low` effort) or **`oc`** (OpenCode v2 `$0` free models on public repos).
2. **Left sidebar (1 workspace per repo or worktree):**
   - Never run two editing agents in the same folder on the same branch—they will overwrite each other.
   - **Golden Rule of Multi-Session Coding:** **1 Workspace = 1 Separate Repo OR 1 Separate `worktrunk` (`wt`) Branch.**
3. **Right pane (`lazygit` / `lg`):**
   - Watch every agent edit land in real time in `[2]-Files` and `[0]-Patch`, stage surgically with `Space`, or discard bad edits in two keystrokes (`d`).

---

## Part 2 — Complete Keystroke, Arrow & Command Reference

### Sheet A — `cmux` (Your Multi-Session Terminal Cockpit)

| Goal | Exact Keys / Action | Mental Model |
| :--- | :--- | :--- |
| **Create new workspace** | **`Cmd + N`** | Like opening a new IDE window in the left sidebar |
| **Jump to Workspace 1, 2, 3…** | **`Cmd + 1`**, **`Cmd + 2`**, **`Cmd + 3`** (or click card in sidebar) | Instant workspace switch |
| **Rename current workspace** | **`Cmd + Shift + R`** → type name → **`Enter`** | Name them `1-repo-main`, `2-repo-wt`, `3-audit` so you never get lost |
| **Split pane RIGHT** | **`Cmd + D`** | Put `lg` (`lazygit`) or `y` (`yazi`) right beside your agent |
| **Split pane DOWN** | **`Cmd + Shift + D`** | Put a quick test/shell pane underneath |
| **Open embedded Browser pane** | **`Cmd + Shift + L`** | Preview `http://localhost:5173` inside `cmux` |
| **Move cursor between split panes** | **`Cmd + Option + ← / → / ↑ / ↓`** *(or **`Ctrl + Cmd + 1..9`**, or click the pane)* | Move between `agyt` (left) and `lg` (right) |
| **Resize split panes** | **`Ctrl + Shift + H / J / K / L`** (or drag divider with mouse) | Give your agent or diff more breathing room |
| **Close current split pane** | **`Cmd + W`** (or type `exit` + `Enter`) | Clean up extra splits |
| **Toggle left sidebar** | **`Cmd + B`** | Maximize coding screen when focusing |
| **JUMP TO FINISHED AGENT** | **`Cmd + Shift + U`** | **Most important shortcut:** jumps to whichever background workspace pulsed blue waiting for you |

---

### Sheet B — Antigravity CLI (`agy` / `agyt`) Controls

| Goal | Exact Keys / Command | When to Use |
| :--- | :--- | :--- |
| **Start default coding session** | `agyt` | Sandboxed, `accept-edits`, `medium` effort |
| **Start low-quota fast session** | `agy-fast` | Tests, docs, formatting, small fixes |
| **Start deep architecture session** | `agy-deep` | Hard systems, GPU/ML, or security problems |
| **Cycle agent mode live** | **`Shift + Tab`** | Switch `plan` (read-only) ↔ `accept-edits` ↔ `auto` |
| **Prompt history** | **`↑`** / **`↓`** arrows | Reuse or edit previous prompts |
| **Stop/interrupt agent mid-run** | **`Esc`** (or **`Ctrl + C`**) | Immediately halt if it goes in the wrong direction |
| **Switch model mid-session** | Type **`/model`** + **`Enter`** → **`↑`/`↓`** → **`Enter`** | Pick the right capability/cost tier on the fly |
| **Change reasoning effort live** | **`/effort low`** · **`/effort medium`** · **`/effort high`** | Dial quota burn down or up on the fly |
| **Plan before touching code** | **`/plan`** or **`/grill-me`** | Forces a clear spec before multi-file edits |
| **Autonomous edit-test loop** | **`/goal`** | Let `agy` iterate until tests/linters pass |
| **Shrink bloated context** | **`/compact`** | Run when `ctx` hits ~70% (pair with `session-handoff` skill first) |
| **See all shortcuts** | **`?`** (when prompt box is empty) or **`/help`** | Built-in quick reference |
| **Exit `agy`** | **`Ctrl + C`** twice (or **`/exit`**) | Return to normal zsh shell |

---

### Sheet C — `lazygit` (`lg`) Keystroke-by-Keystroke Guide *(Your Visual Git Panel)*

Run **`lg`** in your right split pane. Every action is **1 keystroke**:

| Goal | Exact Keys & Arrows | What Happens |
| :--- | :--- | :--- |
| **Jump to a panel** | Press **`1`** (Status), **`2`** (Files), **`3`** (Branches), **`4`** (Commits), **`5`** (Stash) | Highlighted border shows active panel |
| **Move up/down inside a panel** | **`↑`** / **`↓`** arrows | Right-bottom `[0]-Patch` shows live color diff of highlighted file/commit |
| **Stage or Unstage a file** | Go to **`2`** → **`↑`/`↓`** to file → press **`Space`** | Green = staged, Red = unstaged |
| **Stage ONLY specific lines** | In **`2`**, press **`Enter`** on a file → **`↑`/`↓`** to lines → **`Space`** → **`Esc`** | Surgical partial commits |
| **Undo an agent's bad edit on a file** | In **`2`**, highlight file → press **`d`** → select **discard changes** → **`Enter`** | Instant clean revert |
| **Undo your last Git mistake** | Press **`z`** | Reverts last lazygit action (`Ctrl+Z` = redo) |
| **Commit staged files** | Press **`c`** → type commit message → **`Enter`** | Clean commit without leaving the pane |
| **Push / Pull** | **`Shift + P`** (Push) · **`p`** (Pull) | Sync with GitHub |
| **Open keybinding help inside `lg`** | Press **`?`** (press **`Esc`** to close) | Searchable cheat sheet inside lazygit |
| **Quit `lazygit`** | Press **`q`** | Back to shell |

---

### Sheet D — `yazi` (`y`) File Explorer *(Replaces VS Code File Tree)*

Run **`y`** in a split pane when you want to visually browse folders and read files with syntax highlighting:

| Goal | Exact Keys & Arrows |
| :--- | :--- |
| **Move up / down files** | **`↑`** / **`↓`** arrows |
| **Enter folder** | **`→`** arrow (or **`Enter`**) |
| **Go back to parent folder** | **`←`** arrow |
| **Filter / search filename** | **`/`** → type letters → **`Enter`** (press **`n`** for next match) |
| **Jump to top / bottom** | **`g`** then **`g`** (top) · **`Shift + G`** (bottom) |
| **Open file in default editor** | **`Enter`** (on a file) |
| **Quit `yazi`** | **`q`** |

---

### Sheet E — `worktrunk` (`wt`), `beads` (`bd`) & Everyday Terminal Superpowers

| Tool | Exact Command | What It Does |
| :--- | :--- | :--- |
| **Create isolated parallel branch** | `wt switch -c feat-my-feature` | Creates a brand-new folder + Git branch, copies `.env` via `.worktreeinclude`, and `cd`s into it automatically |
| **List all active worktrees** | `wt list` | Shows every parallel branch and its status |
| **Switch back to `main`** | `wt switch main` | Jumps straight back to main worktree |
| **Delete finished worktree** | `wt remove` | Cleans up branch + folder after merging |
| **Create / view persistent tasks** | `bd create "Fix X"` · `bd ready` · `bd list` | Shared task graph (`.beads/`) visible to `agyt` and `oc` across sessions |
| **Fuzzy-find any file instantly** | Press **`Ctrl + T`** → type partial name → **`↑`/`↓`** → **`Enter`** | Replaces VS Code `Cmd+P` |
| **Fuzzy-search past commands** | Press **`Ctrl + R`** → type partial command → **`↑`/`↓`** → **`Enter`** | Never retype long commands again |
| **Instant text search across repo** | `rg "search_term"` | Replaces VS Code `Cmd+Shift+F` |
| **Structural code search** | `ast-grep -p 'def $NAME($$$):' src/` | Finds code by syntax tree shape |
| **Check live token savings** | `rtk gain` | Shows exact % of tokens RTK saved you |

---

### Sheet F — `OpenCode v2` (`oc`) Controls *(Your `$0` Overflow & Review Wingman)*

Use **`oc`** on **public repositories** whenever `agy`'s quota bar gets low (`<25%`) or when you want a `$0` second-opinion review. **NEVER use non-ZDR free models on private repositories or secret files.**

| Goal | Exact Keys / Command |
| :--- | :--- |
| **Launch OpenCode** | `oc` |
| **Switch Build ↔ Plan agent** | **`Shift + Tab`** |
| **Open command palette** | **`Ctrl + P`** |
| **Pick a `$0` model (check ZDR tags)** | Type **`/models`** → **`↑`/`↓`** → **`Enter`** |
| **Verify plugins & MCP loaded** | **`/plugins`** · **`/mcps`** |
| **Stop generation / Exit** | **`Esc`** (stop) · **`Ctrl + C`** (exit) |

---

## Part 3 — Complete Real-World Workflow Loop

```mermaid
flowchart TD
    Start["1. Pick a Task"] --> Isolate["2. In cmux WS2: wt switch -c feat-name<br/>(Fresh isolated worktree + .env copied)"]
    Isolate --> Plan["3. Run agyt -> type /plan or /grill-me<br/>(Align on design BEFORE editing files)"]
    Plan --> Code["4. Agent codes in accept-edits mode<br/>(Hooks auto-run: RTK + token-guard + ruff + pyright)"]
    Code --> Multi["5. While WS2 works, Cmd+1 or Cmd+3<br/>work on another repo in parallel"]
    Multi --> Alert["6. Blue ring pulses -> press Cmd+Shift+U<br/>(Instant jump to finished agent)"]
    Alert --> Diff["7. Click right pane (lg) -> press 2 -> ↑/↓<br/>Inspect every line changed"]
    Diff --> Good{"Diff clean &<br/>tests pass?"}
    Good -->|"No"| Fix["Press d in lg to discard OR<br/>ask agent to fix"] --> Code
    Good -->|"Yes"| Ship["8. Stage (Space) -> Commit (c) -> Push (Shift+P)<br/>Optionally review via oc on public repos"]
    Ship --> Clean["9. Clean up: wt remove + bd close"]
```

---

## Part 4 — 7-Day Hands-On Learning Plan

Do **one short drill per day** — by Day 7, terminal-native multi-agent coding becomes muscle memory.

### Drill 0 — Workspace Setup (5 Minutes)

1. **Workspace 1 (`1-main`):**
   - Press **`Cmd + Shift + R`** → rename to `1-repo-main` → **`Enter`**.
   - Split right (**`Cmd + D`**) and launch **`lg`**.
   - Click the left pane (**`Cmd + Option + ←`**) and launch **`agyt`**.
2. **Workspace 2 (`2-worktree`):**
   - Press **`Cmd + N`**, rename with **`Cmd + Shift + R`** → `2-repo-wt`.
   - Run `cd ~/projects/<your-repo> && wt switch -c feat-practice` to create an isolated worktree.
3. **Workspace 3 (`3-second-repo`):**
   - Press **`Cmd + N`**, rename to `3-second-repo`, open a second repository, split right with `lg`, and launch `agyt` or `oc`.
4. **Flip across all three with `Cmd + 1`, `Cmd + 2`, `Cmd + 3`:** Verify each sidebar card shows its own directory and branch.

---

### Day 1 — Master Navigation (`cmux` + `lg` + `y` + `fzf`)
- **Goal:** Stay entirely inside `cmux` for one full coding session.
- **Practice:**
  1. In Workspace 1 right pane, quit `lg` with **`q`**, launch **`y`** (`yazi`), browse `src/` using **`↓`** and **`→`**, back out with **`←`**, quit with **`q`**, reopen **`lg`**.
  2. Press **`Ctrl + T`** in a shell pane to fuzzy-select a file.
  3. Run `rg "def " src/ | head -n 20`.

### Day 2 — Master `agy` Modes, Effort & Quota Hygiene
- **Goal:** Control quality vs. quota intentionally using `ctx %` and the rolling quota indicator.
- **Practice:**
  1. Inside `agyt`, press **`Shift + Tab`** three times to cycle `plan` → `accept-edits` → `auto`. Leave it on `accept-edits`.
  2. Type `/model` + **`Enter`** to inspect available model tiers.
  3. Start a real task with **`/plan`** before making edits.
  4. Run `rtk gain` in a shell pane to verify real token-compression savings.

### Day 3 — Master Parallel Multi-Session Coding (`wt` + `Cmd+Shift+U`)
- **Goal:** Run **2 agents simultaneously** on 2 different tasks without collisions.
- **Practice:**
  1. In Workspace 2, run `wt switch -c feat-test-cleanup` and give `agyt` a real task.
  2. Press **`Cmd + 3`** immediately and start a second task in another repo.
  3. When Workspace 2's sidebar card pulses blue, press **`Cmd + Shift + U`** to jump straight to the finished agent.
  4. Inspect the diff in `lg` (`2` → `↑`/`↓`), then clean up with `wt switch main && wt remove feat-test-cleanup`.

### Day 4 — Master `$0` Overflow (`oc`) & Cross-Model Reviews
- **Goal:** Stay productive even when rolling quota dips.
- **Practice:**
  1. Inside a **public** repository, launch **`oc`**.
  2. Run **`/plugins`** (confirm 0 failed plugins) and **`/models`** (pick a ZDR-marked `$0` model).
  3. Ask `oc` to review `git diff` from a feature built in `agyt` using `free-second-opinion-review`.
  4. Test `token-guard` live: ask `oc` or `agyt` to "read `uv.lock`" — confirm the firewall blocks it immediately.

### Day 5 — Master Custom Coding Skills & Beads (`bd`)
- **Goal:** Use persistent task memory and domain-specialized skills so prompts stay short and sharp.
- **Practice:**
  1. Run `bd create "Audit module X"` then `bd ready`.
  2. Invoke a domain skill (`gpu-ml-perf-audit`, `security-diff-gate`, or `python-strict-gate`) on a real module.
  3. Before closing a long session (`ctx > 65%`), run `session-handoff` → then **`/compact`**.

### Day 6 — Full-Stack UI Inside `cmux` (Embedded Browser + `agent-browser`)
- **Goal:** Frontend + backend iteration without leaving `cmux`.
- **Practice:**
  1. Start your Vite dev server in a bottom split (`Cmd + Shift + D` → `npm run dev`).
  2. Press **`Cmd + Shift + L`** to open `cmux`'s embedded browser at `http://localhost:5173`.
  3. Ask `agyt` to verify a UI flow with **`ui-verify-agent-browser`**.

### Day 7 — Full End-to-End Ship (Zero IDE)
- **Goal:** Ship a real feature from branch → `/plan` → code → `ruff`/`pyright`/`pytest` hooks → `oc` review (public repos) → `lg` commit & push → `wt remove` → `rtk gain` check — **all inside `cmux`**.
- **Bonus:** Run `quota-and-context-audit` inside `agyt` to tune your setup.

---

## Quick Emergency Cheat Card

| Panic Situation | Instant Fix |
| :--- | :--- |
| "I don't know which pane my cursor is in" | Click the pane with your mouse (or press `Cmd + Option + Arrow`) |
| "An agent is doing the wrong thing" | Press **`Esc`** (or **`Ctrl + C`**) immediately |
| "An agent messed up my files" | Switch to **`lg`** → press **`2`** → highlight file → press **`d`** → discard changes |
| "I forgot all `lazygit` keys" | Press **`?`** inside `lg` |
| "I forgot all `agy` commands" | Type **`/help`** inside `agyt` |
| "Antigravity quota hit 0%" | Switch public-repo tasks to **`oc`** (`$0` models); `"useG1Credits": false` guarantees `$0` overage |
| "I got stuck inside a terminal TUI" | Try **`q`**, then **`Esc`**, then **`Ctrl + C`** |
