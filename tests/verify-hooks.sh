#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)

TOKEN_GUARD="$REPO_ROOT/plugins/agy-coding-kit/scripts/token-guard.sh"
RTK_REWRITE="$REPO_ROOT/plugins/agy-coding-kit/scripts/rtk-rewrite.sh"
QUALITY_GATE="$REPO_ROOT/plugins/agy-coding-kit/scripts/quality-gate.sh"
STOP_GATE="$REPO_ROOT/plugins/agy-coding-kit/scripts/stop-gate-and-notify.sh"
INSTALL_SH="$REPO_ROOT/scripts/install.sh"

# Match hooks.json execution shell (/bin/bash on macOS is bash 3.2)
HOOK_BASH="/bin/bash"

PASS=0
FAIL=0

pass() {
  PASS=$((PASS + 1))
  printf '  PASS: %s\n' "$1"
}

fail() {
  FAIL=$((FAIL + 1))
  printf '  FAIL: %s\n' "$1" >&2
}

assert_eq() {
  local desc="$1"
  local actual="$2"
  local expected="$3"
  if [ "$actual" = "$expected" ]; then
    pass "$desc"
  else
    fail "$desc (expected='$expected', actual='$actual')"
  fi
}

assert_contains() {
  local desc="$1"
  local haystack="$2"
  local needle="$3"
  if [[ "$haystack" == *"$needle"* ]]; then
    pass "$desc"
  else
    fail "$desc (missing substring '$needle' in '$haystack')"
  fi
}

TMP_ROOT=$(mktemp -d)
trap 'rm -rf "$TMP_ROOT"' EXIT

echo "=== 1. Shell syntax checks (/bin/bash -n, bash -n, zsh -n) ==="
while IFS= read -r shfile; do
  if "$HOOK_BASH" -n "$shfile" && bash -n "$shfile"; then
    pass "bash -n ${shfile#"$REPO_ROOT"/}"
  else
    fail "bash -n ${shfile#"$REPO_ROOT"/}"
  fi
done < <(find "$REPO_ROOT" -name '*.sh' -not -path '*/.git/*' | sort)

if command -v zsh >/dev/null 2>&1; then
  if zsh -n "$REPO_ROOT/config/shell/zshrc.snippet"; then
    pass "zsh -n config/shell/zshrc.snippet"
  else
    fail "zsh -n config/shell/zshrc.snippet"
  fi
fi

echo "=== 2. JSON validation (jq empty) ==="
while IFS= read -r jfile; do
  if jq empty "$jfile" >/dev/null 2>&1; then
    pass "jq empty ${jfile#"$REPO_ROOT"/}"
  else
    fail "jq empty ${jfile#"$REPO_ROOT"/}"
  fi
done < <(find "$REPO_ROOT" -name '*.json' -not -path '*/.git/*' | sort)

echo "=== 3. token-guard.sh tests (via $HOOK_BASH) ==="
run_tg_path() {
  local tool="$1"
  local path="$2"
  jq -n --arg t "$tool" --arg p "$path" '{toolCall:{name:$t,args:{Path:$p}}}' \
    | "$HOOK_BASH" "$TOKEN_GUARD" \
    | jq -r '.decision'
}

run_tg_cmd() {
  local cmd="$1"
  jq -n --arg c "$cmd" '{toolCall:{name:"run_command",args:{CommandLine:$c}}}' \
    | "$HOOK_BASH" "$TOKEN_GUARD" \
    | jq -r '.decision'
}

# File path denials
assert_eq "deny read_file uv.lock"              "$(run_tg_path read_file uv.lock)"                     "deny"
assert_eq "deny read_file nested lockfile"      "$(run_tg_path read_file ui/package-lock.json)"        "deny"
assert_eq "deny read_file .env"                 "$(run_tg_path read_file .env)"                        "deny"
assert_eq "deny read_file .env.local"           "$(run_tg_path read_file /tmp/.env.local)"             "deny"
assert_eq "deny read_file .env.example.local"   "$(run_tg_path read_file .env.example.local)"          "deny"
assert_eq "deny read_file uppercase .ENV"       "$(run_tg_path read_file /tmp/.ENV)"                   "deny"
assert_eq "deny read_file .venv tree"           "$(run_tg_path read_file .venv/lib/site.py)"           "deny"
assert_eq "deny read_file node_modules"         "$(run_tg_path read_file ui/node_modules/a/b.js)"      "deny"
assert_eq "deny read_file minified bundle"      "$(run_tg_path read_file dist/app.min.js)"             "deny"
assert_eq "deny read_file id_ed25519"           "$(run_tg_path read_file /tmp/id_ed25519)"             "deny"
assert_eq "deny read_file private pem"          "$(run_tg_path read_file certs/server.pem)"            "deny"

# File path allows
assert_eq "allow read_file .env.example"        "$(run_tg_path read_file .env.example)"                "allow"
assert_eq "allow read_file .env.sample"         "$(run_tg_path read_file config/.env.sample)"          "allow"
assert_eq "allow read_file .env.template"       "$(run_tg_path read_file .env.template)"               "allow"
assert_eq "allow read_file pyproject.toml"      "$(run_tg_path read_file pyproject.toml)"              "allow"
assert_eq "allow read_file public ssh key"      "$(run_tg_path read_file /tmp/id_ed25519.pub)"         "allow"
assert_eq "allow read_file build_helper.py"     "$(run_tg_path read_file src/build_helper.py)"         "allow"

# Shell command denials (including hardened bypass regressions)
assert_eq "deny cat .env"                       "$(run_tg_cmd 'cat .env')"                             "deny"
assert_eq "deny cat<.env redirection"           "$(run_tg_cmd 'cat<.env')"                             "deny"
assert_eq "deny cat .env.example.local"         "$(run_tg_cmd 'cat .env.example.local')"               "deny"
assert_eq "deny head uv.lock"                   "$(run_tg_cmd 'head -n 20 uv.lock')"                   "deny"
assert_eq "deny rtk cat .env.prod"              "$(run_tg_cmd 'rtk cat .env.prod')"                    "deny"
assert_eq "deny chained git + cat .env"         "$(run_tg_cmd 'git status && cat .env')"               "deny"
assert_eq "deny subshell cat .env"              "$(run_tg_cmd 'echo $(cat .env)')"                     "deny"
assert_eq "deny grep -f .env"                   "$(run_tg_cmd 'grep -f .env README.md')"               "deny"
assert_eq "deny rg -f .env"                     "$(run_tg_cmd 'rg -f .env src/')"                      "deny"
assert_eq "deny rg --file=.env"                 "$(run_tg_cmd 'rg --file=.env src/')"                  "deny"
assert_eq "deny rg -f.env"                      "$(run_tg_cmd 'rg -f.env src/')"                       "deny"
assert_eq "deny rg targeting .env"              "$(run_tg_cmd 'rg TOKEN .env')"                        "deny"
assert_eq "deny sed -f .env"                    "$(run_tg_cmd 'sed -f .env README.md')"                "deny"
assert_eq "deny sed --file=.env"                "$(run_tg_cmd 'sed --file=.env README.md')"            "deny"
assert_eq "deny jq --rawfile s .env"            "$(run_tg_cmd 'jq --rawfile s .env -n $s')"            "deny"
assert_eq "deny inline python open .env"        "$(run_tg_cmd "python3 -c 'print(open(\".env\").read())'")"                  "deny"
assert_eq "deny inline python semicolon .env"   "$(run_tg_cmd "python3 -c 'import os; print(open(\".env\").read())'")"       "deny"
assert_eq "deny inline python .env.example.loc" "$(run_tg_cmd "python3 -c 'open(\".env.example.local\").read()'")"           "deny"
assert_eq "deny inline python mixed example+env" "$(run_tg_cmd "python3 -c 'open(\".env.example\"); open(\".env\")'")"       "deny"
assert_eq "deny inline python open uv.lock"     "$(run_tg_cmd "python3 -c 'open(\"uv.lock\").read()'")"                      "deny"

# Shell command allows
assert_eq "allow git status"                    "$(run_tg_cmd 'git status')"                           "allow"
assert_eq "allow git diff --stat"               "$(run_tg_cmd 'git diff --stat')"                      "allow"
assert_eq "allow rg pattern named build"        "$(run_tg_cmd 'rg build src/')"                        "allow"
assert_eq "allow grep pattern env in src"       "$(run_tg_cmd 'grep -n env src/app.py')"               "allow"
assert_eq "allow cat .env.example"              "$(run_tg_cmd 'cat .env.example')"                     "allow"
assert_eq "allow .venv/bin/pytest"              "$(run_tg_cmd '.venv/bin/pytest -q')"                  "allow"
assert_eq "allow inline python .env.example"    "$(run_tg_cmd "python3 -c 'open(\".env.example\").read()'")" "allow"
assert_eq "allow inline python benign"          "$(run_tg_cmd "python3 -c 'print(1+1)'")"              "allow"
assert_eq "allow jq on package.json"            "$(run_tg_cmd 'jq .version package.json')"             "allow"
assert_eq "allow empty stdin"                   "$(printf '' | "$HOOK_BASH" "$TOKEN_GUARD" | jq -r '.decision')" "allow"

echo "=== 4. OpenCode token-guard.ts parity tests (Node) ==="
if command -v node >/dev/null 2>&1; then
  TS_OUT=$(REPO_ROOT="$REPO_ROOT" node --input-type=module <<'NODE_TEST'
import path from "node:path";
import { pathToFileURL } from "node:url";

const modUrl = pathToFileURL(path.join(process.env.REPO_ROOT, "config/opencode/plugins/token-guard.ts")).href;
const { default: plugin } = await import(modUrl);

let hook2;
await plugin.setup({ tool: { hook: (_name, fn) => { hook2 = fn; } } });
const srv1 = await plugin.server();
const hook1 = srv1["tool.execute.before"];

const cases = [
  ["read", { filePath: "uv.lock" }, true],
  ["read", { filePath: ".env" }, true],
  ["read", { filePath: ".env.local" }, true],
  ["read", { filePath: ".env.example" }, false],
  ["read", { filePath: ".env.example.local" }, true],
  ["read", { filePath: "/tmp/id_ed25519" }, true],
  ["read", { filePath: "/tmp/id_ed25519.pub" }, false],
  ["read", { filePath: "src/build_helper.py" }, false],
  ["bash", { command: "cat .env" }, true],
  ["bash", { command: "cat<.env" }, true],
  ["bash", { command: "cat .env.example" }, false],
  ["bash", { command: "cat .env.example.local" }, true],
  ["bash", { command: "grep -f .env README.md" }, true],
  ["bash", { command: "rg -f .env src/" }, true],
  ["bash", { command: "rg --file=.env src/" }, true],
  ["bash", { command: "rg -f.env src/" }, true],
  ["bash", { command: "sed -f .env README.md" }, true],
  ["bash", { command: "sed --file=.env README.md" }, true],
  ["bash", { command: "jq --rawfile s .env -n '$s'" }, true],
  ["bash", { command: "python3 -c 'open(\".env\").read()'" }, true],
  ["bash", { command: "python3 -c 'import os; print(open(\".env\").read())'" }, true],
  ["bash", { command: "python3 -c 'open(\".env.example\").read()'" }, false],
  ["bash", { command: "python3 -c 'open(\".env.example.local\").read()'" }, true],
  ["bash", { command: "python3 -c 'open(\".env.example\"); open(\".env\")'" }, true],
  ["bash", { command: "git status" }, false],
  ["bash", { command: "rg build src/" }, false],
];

let failed = 0;
for (const [tool, input, expectBlocked] of cases) {
  let b2 = false, b1 = false;
  try { hook2({ tool, input }); } catch { b2 = true; }
  try { hook1({ tool }, { args: input }); } catch { b1 = true; }
  if (b2 !== expectBlocked || b1 !== expectBlocked) {
    failed++;
    console.error(`MISMATCH ${tool} ${JSON.stringify(input)}: expected=${expectBlocked} v2=${b2} v1=${b1}`);
  }
}
console.log(`TS_CASES=${cases.length} TS_FAILED=${failed}`);
process.exit(failed > 0 ? 1 : 0);
NODE_TEST
  ) && pass "token-guard.ts v2+v1 parity ($TS_OUT)" || fail "token-guard.ts v2+v1 parity ($TS_OUT)"
else
  echo "  SKIP: node not installed; skipping token-guard.ts parity tests"
fi

echo "=== 5. rtk-rewrite.sh tests (deterministic mock rtk via $HOOK_BASH) ==="
TMP_BIN="$TMP_ROOT/mock-bin"
mkdir -p "$TMP_BIN"

cat > "$TMP_BIN/rtk" <<'MOCK'
#!/usr/bin/env bash
if [ "${1:-}" = "rewrite" ]; then
  shift
  [ "${1:-}" = "--" ] && shift
  cmd="$*"
  case "$cmd" in
    "forbidden-cmd"*)
      echo "Blocked by mock RTK policy"
      exit 2
      ;;
    "noop-cmd"*)
      exit 1
      ;;
    *)
      printf 'rtk %s\n' "$cmd"
      exit 0
      ;;
  esac
fi
exit 0
MOCK
chmod +x "$TMP_BIN/rtk"

run_rtk_decision() {
  local cmd="$1"
  PATH="$TMP_BIN:$PATH" jq -n --arg c "$cmd" '{toolCall:{name:"run_command",args:{CommandLine:$c}}}' \
    | PATH="$TMP_BIN:$PATH" "$HOOK_BASH" "$RTK_REWRITE" \
    | jq -r '.decision'
}

run_rtk_overwrite() {
  local cmd="$1"
  PATH="$TMP_BIN:$PATH" jq -n --arg c "$cmd" '{toolCall:{name:"run_command",args:{CommandLine:$c}}}' \
    | PATH="$TMP_BIN:$PATH" "$HOOK_BASH" "$RTK_REWRITE" \
    | jq -r '.overwrite.CommandLine // empty'
}

# Safe read-only commands -> allow + rewritten
assert_eq "rtk allow git status"                "$(run_rtk_decision 'git status')"                     "allow"
assert_eq "rtk overwrite git status"            "$(run_rtk_overwrite 'git status')"                    "rtk git status"
assert_eq "rtk allow git diff"                  "$(run_rtk_decision 'git diff src/')"                  "allow"
assert_eq "rtk allow git branch -a"             "$(run_rtk_decision 'git branch -a')"                  "allow"
assert_eq "rtk allow git branch --show-current" "$(run_rtk_decision 'git branch --show-current')"      "allow"
assert_eq "rtk allow pytest -q"                 "$(run_rtk_decision 'pytest -q')"                      "allow"
assert_eq "rtk allow ruff check src/"           "$(run_rtk_decision 'ruff check src/')"                "allow"
assert_eq "rtk passthrough already rtk"         "$(run_rtk_overwrite 'rtk git status')"                ""

# Mutating / dangerous commands -> downgraded to ask
assert_eq "rtk ask git branch new-branch"       "$(run_rtk_decision 'git branch new-branch')"          "ask"
assert_eq "rtk ask git branch -D old"           "$(run_rtk_decision 'git branch -D old')"              "ask"
assert_eq "rtk ask git diff --output=x"         "$(run_rtk_decision 'git diff --output=out.patch')"    "ask"
assert_eq "rtk ask find -delete"                "$(run_rtk_decision 'find . -name "*.tmp" -delete')"   "ask"
assert_eq "rtk ask find -exec"                  "$(run_rtk_decision 'find . -exec echo {} \;')"        "ask"
assert_eq "rtk ask rg --pre"                    "$(run_rtk_decision 'rg --pre=sh pat src/')"           "ask"
assert_eq "rtk ask ruff --fix"                  "$(run_rtk_decision 'ruff check --fix src/')"          "ask"
assert_eq "rtk ask ruff format"                 "$(run_rtk_decision 'ruff format .')"                  "ask"
assert_eq "rtk ask chained command"             "$(run_rtk_decision 'git status && rm -rf /tmp/x')"    "ask"

# Deny policy passthrough
assert_eq "rtk deny policy exit 2"              "$(run_rtk_decision 'forbidden-cmd')"                  "deny"
assert_eq "rtk allow unrewritten noop"          "$(run_rtk_decision 'noop-cmd')"                       "allow"

echo "=== 6. quality-gate.sh positive & negative fixture tests ==="
assert_eq "quality-gate empty stdin" \
  "$(printf '' | "$HOOK_BASH" "$QUALITY_GATE" | jq -c '.')" \
  "{}"

QG_REPO="$TMP_ROOT/qg-repo"
mkdir -p "$QG_REPO/.venv/bin" "$QG_REPO/src"
git -C "$QG_REPO" init -q
printf 'import os\n' > "$QG_REPO/src/bad.py"
printf 'x = 1\n' > "$QG_REPO/.venv/ignored.py"

cat > "$QG_REPO/.venv/bin/ruff" <<'MOCK'
#!/usr/bin/env bash
echo "src/bad.py:1:1: F401 unused import os"
exit 1
MOCK
chmod +x "$QG_REPO/.venv/bin/ruff"

QG_ERR_OUT=$(jq -n --arg f "$QG_REPO/src/bad.py" --arg c "$QG_REPO" '{toolCall:{args:{Path:$f}},cwd:$c}' \
  | "$HOOK_BASH" "$QUALITY_GATE" | jq -r '.overwriteResult // empty')
assert_contains "quality-gate catches ruff lint error" "$QG_ERR_OUT" "[quality-gate: ruff]"

QG_VENV_OUT=$(jq -n --arg f "$QG_REPO/.venv/ignored.py" --arg c "$QG_REPO" '{toolCall:{args:{Path:$f}},cwd:$c}' \
  | "$HOOK_BASH" "$QUALITY_GATE" | jq -c '.')
assert_eq "quality-gate skips .venv file" "$QG_VENV_OUT" "{}"

cat > "$QG_REPO/.venv/bin/ruff" <<'MOCK'
#!/usr/bin/env bash
exit 0
MOCK
QG_CLEAN_OUT=$(jq -n --arg f "$QG_REPO/src/bad.py" --arg c "$QG_REPO" '{toolCall:{args:{Path:$f}},cwd:$c}' \
  | "$HOOK_BASH" "$QUALITY_GATE" | jq -c '.')
assert_eq "quality-gate passes clean python file" "$QG_CLEAN_OUT" "{}"

# ast-grep negative fixture for TypeScript
printf 'ruleDirs: [rules]\n' > "$QG_REPO/sgconfig.yml"
printf 'eval("1+1");\n' > "$QG_REPO/src/app.ts"
cat > "$TMP_BIN/ast-grep" <<'MOCK'
#!/usr/bin/env bash
echo "src/app.ts:1: error[no-eval]: Avoid eval()"
exit 1
MOCK
chmod +x "$TMP_BIN/ast-grep"
QG_SG_OUT=$(jq -n --arg f "$QG_REPO/src/app.ts" --arg c "$QG_REPO" '{toolCall:{args:{Path:$f}},cwd:$c}' \
  | PATH="$TMP_BIN:$PATH" "$HOOK_BASH" "$QUALITY_GATE" | jq -r '.overwriteResult // empty')
assert_contains "quality-gate catches ast-grep ts error" "$QG_SG_OUT" "[quality-gate: ast-grep]"

echo "=== 7. stop-gate-and-notify.sh positive & negative fixture tests ==="
SG_REPO="$TMP_ROOT/sg-repo"
mkdir -p "$SG_REPO/.venv/bin" "$SG_REPO/node_modules/.bin"
git -C "$SG_REPO" init -q
printf 'x: int = "bad"\n' > "$SG_REPO/mod.py"

NOTIFY_LOG="$TMP_ROOT/cmux-notify.log"
cat > "$TMP_BIN/mock-cmux" <<MOCK
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$NOTIFY_LOG"
MOCK
chmod +x "$TMP_BIN/mock-cmux"

# USER_CANCELED stops without notifying
assert_eq "stop-gate USER_CANCELED stops" \
  "$(jq -n '{terminationReason:"USER_CANCELED"}' | STOP_GATE_CMUX_BIN="$TMP_BIN/mock-cmux" "$HOOK_BASH" "$STOP_GATE" | jq -r '.decision')" \
  "stop"
assert_eq "stop-gate USER_CANCELED suppresses notify" "$( [ -f "$NOTIFY_LOG" ] && echo yes || echo no )" "no"

# Failing pyright -> continue + suppress cmux notify
cat > "$SG_REPO/.venv/bin/pyright" <<'MOCK'
#!/usr/bin/env bash
echo '{"summary":{"errorCount":1},"generalDiagnostics":[{"severity":"error","file":"mod.py","range":{"start":{"line":0}},"message":"Type str cannot be assigned to int"}]}'
exit 1
MOCK
chmod +x "$SG_REPO/.venv/bin/pyright"

SG_PY_RES=$(jq -n --arg c "$SG_REPO" '{terminationReason:"NO_TOOL_CALL",continuationActive:false,fullyIdle:true,cwd:$c}' \
  | STOP_GATE_CMUX_BIN="$TMP_BIN/mock-cmux" "$HOOK_BASH" "$STOP_GATE")
assert_eq "stop-gate pyright error continues" "$(printf '%s' "$SG_PY_RES" | jq -r '.decision')" "continue"
assert_contains "stop-gate pyright error reason" "$(printf '%s' "$SG_PY_RES" | jq -r '.reason')" "[stop-gate: pyright]"
assert_eq "stop-gate pyright error suppresses notify" "$( [ -f "$NOTIFY_LOG" ] && echo yes || echo no )" "no"

# Clean pyright -> stop + fire cmux notify
cat > "$SG_REPO/.venv/bin/pyright" <<'MOCK'
#!/usr/bin/env bash
echo '{"summary":{"errorCount":0},"generalDiagnostics":[]}'
exit 0
MOCK
SG_CLEAN_RES=$(jq -n --arg c "$SG_REPO" '{terminationReason:"NO_TOOL_CALL",continuationActive:false,fullyIdle:true,cwd:$c}' \
  | STOP_GATE_CMUX_BIN="$TMP_BIN/mock-cmux" "$HOOK_BASH" "$STOP_GATE")
assert_eq "stop-gate clean pyright stops" "$(printf '%s' "$SG_CLEAN_RES" | jq -r '.decision')" "stop"
assert_eq "stop-gate clean pyright notifies cmux" "$( [ -f "$NOTIFY_LOG" ] && echo yes || echo no )" "yes"

# Failing tsc -> continue + suppress cmux notify
rm -f "$NOTIFY_LOG"
echo '{}' > "$SG_REPO/tsconfig.json"
echo 'const x: number = "bad";' > "$SG_REPO/app.ts"
cat > "$SG_REPO/node_modules/.bin/tsc" <<'MOCK'
#!/usr/bin/env bash
echo 'app.ts(1,7): error TS2322: Type string is not assignable to type number.'
exit 2
MOCK
chmod +x "$SG_REPO/node_modules/.bin/tsc"

SG_TS_RES=$(jq -n --arg c "$SG_REPO" '{terminationReason:"NO_TOOL_CALL",continuationActive:false,fullyIdle:true,cwd:$c}' \
  | STOP_GATE_CMUX_BIN="$TMP_BIN/mock-cmux" "$HOOK_BASH" "$STOP_GATE")
assert_eq "stop-gate tsc error continues" "$(printf '%s' "$SG_TS_RES" | jq -r '.decision')" "continue"
assert_contains "stop-gate tsc error reason" "$(printf '%s' "$SG_TS_RES" | jq -r '.reason')" "[stop-gate: tsc"
assert_eq "stop-gate tsc error suppresses notify" "$( [ -f "$NOTIFY_LOG" ] && echo yes || echo no )" "no"

echo "=== 8. scripts/install.sh isolated HOME tests ==="
INST_DRY="$TMP_ROOT/home-dry"
mkdir -p "$INST_DRY"
HOME="$INST_DRY" "$INSTALL_SH" --dry-run --skip-packages >/dev/null
assert_eq "install.sh --dry-run creates zero files" "$(find "$INST_DRY" -mindepth 1 | wc -l | tr -d ' ')" "0"

INST_HOME="$TMP_ROOT/home-real"
mkdir -p "$INST_HOME"
HOME="$INST_HOME" "$INSTALL_SH" --skip-packages >/dev/null
assert_eq "install.sh installs all 10 custom skills" \
  "$(find "$INST_HOME/.agents/skills" -name 'SKILL.md' | wc -l | tr -d ' ')" "10"
assert_eq "install.sh installs executable token-guard.sh" \
  "$( [ -x "$INST_HOME/.gemini/config/plugins/agy-coding-kit/scripts/token-guard.sh" ] && echo yes || echo no )" "yes"

# Preserves existing user settings.json on re-run without --force
echo '{"custom":true}' > "$INST_HOME/.gemini/antigravity-cli/settings.json"
HOME="$INST_HOME" "$INSTALL_SH" --skip-packages >/dev/null
assert_eq "install.sh re-run preserves user settings.json" \
  "$(jq -r '.custom // false' "$INST_HOME/.gemini/antigravity-cli/settings.json")" "true"

# Pre-existing symlink pointing back to repo file does not crash cp
ln -sfn "$REPO_ROOT/plugins/agy-coding-kit/plugin.json" "$INST_HOME/.gemini/config/plugins/agy-coding-kit/plugin.json"
HOME="$INST_HOME" "$INSTALL_SH" --skip-packages >/dev/null
assert_eq "install.sh replaces self-symlink cleanly" \
  "$( [ -f "$INST_HOME/.gemini/config/plugins/agy-coding-kit/plugin.json" ] && [ ! -L "$INST_HOME/.gemini/config/plugins/agy-coding-kit/plugin.json" ] && echo yes || echo no )" "yes"

# --force overwrites user settings.json
HOME="$INST_HOME" "$INSTALL_SH" --skip-packages --force >/dev/null
assert_eq "install.sh --force overwrites user settings.json" \
  "$(jq -r '.useG1Credits' "$INST_HOME/.gemini/antigravity-cli/settings.json")" "false"

# --link symlinks managed plugin/skill files while keeping settings.json copied
INST_LINK="$TMP_ROOT/home-link"
mkdir -p "$INST_LINK"
HOME="$INST_LINK" "$INSTALL_SH" --skip-packages --link >/dev/null
assert_eq "install.sh --link symlinks plugin.json" \
  "$( [ -L "$INST_LINK/.gemini/config/plugins/agy-coding-kit/plugin.json" ] && echo yes || echo no )" "yes"
assert_eq "install.sh --link copies user settings.json" \
  "$( [ -f "$INST_LINK/.gemini/antigravity-cli/settings.json" ] && [ ! -L "$INST_LINK/.gemini/antigravity-cli/settings.json" ] && echo yes || echo no )" "yes"

echo "=== Summary: $PASS passed, $FAIL failed ==="
[ "$FAIL" -eq 0 ]
