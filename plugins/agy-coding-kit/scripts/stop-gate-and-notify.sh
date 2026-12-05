#!/usr/bin/env bash
set -euo pipefail

command -v jq >/dev/null 2>&1 || { echo '{"decision":"stop"}'; exit 0; }

INPUT=$(cat)
[ -z "$INPUT" ] && { echo '{"decision":"stop"}'; exit 0; }

TERM_REASON=$(printf '%s' "$INPUT" | jq -r '.terminationReason // "NO_TOOL_CALL"')
CONT_ACTIVE=$(printf '%s' "$INPUT" | jq -r '.continuationActive // false')
FULLY_IDLE=$(printf '%s' "$INPUT" | jq -r '.fullyIdle // true')
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // .workspaceRoot // empty')

# Never notify or gate on user cancellation
if [ "$TERM_REASON" = "USER_CANCELED" ]; then
  echo '{"decision":"stop"}'
  exit 0
fi

if [ -n "$CWD" ] && [ -d "$CWD" ]; then
  cd "$CWD"
fi

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$REPO_ROOT"
REPO_NAME=$(basename "$REPO_ROOT")

notify_done() {
  [ "${STOP_GATE_NO_NOTIFY:-0}" = "1" ] && return 0

  local cmux_bin="${STOP_GATE_CMUX_BIN:-}"
  if [ -z "$cmux_bin" ] && command -v cmux >/dev/null 2>&1; then
    cmux_bin=$(command -v cmux)
  fi

  local title="Antigravity ($REPO_NAME)"
  local body="Turn finished cleanly."

  if [ -n "$cmux_bin" ] && { [ -n "${CMUX_WORKSPACE_ID:-}" ] || [ -n "${CMUX_SURFACE_ID:-}" ] || [ -n "${STOP_GATE_CMUX_BIN:-}" ]; }; then
    "$cmux_bin" notify --title "$title" --body "$body" >/dev/null 2>&1 || true
  elif command -v osascript >/dev/null 2>&1; then
    # Pass title/body as argv parameters to avoid AppleScript string-injection issues
    osascript -e 'on run {t, b}' -e 'display notification b with title t' -e 'end run' "$title" "$body" >/dev/null 2>&1 || true
  fi
}

repo_uses_pyright() {
  [ -x "$REPO_ROOT/.venv/bin/pyright" ] && return 0
  [ -f "$REPO_ROOT/pyrightconfig.json" ] && return 0
  [ -f "$REPO_ROOT/pyproject.toml" ] && grep -q '\[tool\.pyright\]' "$REPO_ROOT/pyproject.toml" 2>/dev/null && return 0
  return 1
}

ERRORS=""

# Run strict typecheck gates only on first clean idle turn
if [ "$TERM_REASON" = "NO_TOOL_CALL" ] && [ "$CONT_ACTIVE" = "false" ] && [ "$FULLY_IDLE" = "true" ]; then
  # Collect modified/untracked files from git using NUL-delimited output (safe for spaces/unicode/renames)
  MOD_FILES=()
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    skip_next=0
    while IFS= read -r -d '' entry; do
      if [ "$skip_next" -eq 1 ]; then
        skip_next=0
        continue
      fi
      [ -z "$entry" ] && continue
      xy="${entry:0:2}"
      rel="${entry:3}"
      # In -z format, rename/copy records are followed by an extra NUL-terminated original path
      case "$xy" in
        R*|C*|*R|*C) skip_next=1 ;;
      esac
      [ -f "$REPO_ROOT/$rel" ] && MOD_FILES+=("$rel")
    done < <(git status --porcelain -uall -z 2>/dev/null || true)
  fi

  # Also accept explicit test-override file list if provided in JSON payload
  while IFS= read -r f; do
    [ -n "$f" ] && MOD_FILES+=("$f")
  done < <(printf '%s' "$INPUT" | jq -r '.modifiedFiles[]? // empty' 2>/dev/null || true)

  # 1. Strict Python pyright check on modified .py files (only in pyright-configured repos)
  PY_FILES=()
  for f in "${MOD_FILES[@]+"${MOD_FILES[@]}"}"; do
    case "$f" in
      *.py)
        case "$f" in
          benchmarks/planted_vulns/*|benchmarks/planted_collisions/*|*/_bundled/*|.venv/*|venv/*|docs/*) ;;
          *) PY_FILES+=("$f") ;;
        esac
        ;;
    esac
  done

  if [ "${#PY_FILES[@]}" -gt 0 ] && repo_uses_pyright; then
    PYRIGHT=""
    if [ -x "$REPO_ROOT/.venv/bin/pyright" ]; then
      PYRIGHT="$REPO_ROOT/.venv/bin/pyright"
    elif command -v pyright >/dev/null 2>&1; then
      PYRIGHT=$(command -v pyright)
    fi

    if [ -n "$PYRIGHT" ]; then
      PY_JSON=""
      PY_RC=0
      PY_JSON=$("$PYRIGHT" --outputjson "${PY_FILES[@]}" 2>/dev/null) || PY_RC=$?
      if [ "$PY_RC" -ne 0 ] && [ -n "$PY_JSON" ]; then
        ERR_COUNT=$(printf '%s' "$PY_JSON" | jq -r '.summary.errorCount // 0' 2>/dev/null || echo 0)
        if [[ "$ERR_COUNT" =~ ^[0-9]+$ ]] && [ "$ERR_COUNT" -gt 0 ]; then
          PY_SUMMARY=$(printf '%s' "$PY_JSON" | jq -r '
            [.generalDiagnostics[] | select(.severity == "error") |
              "\(.file):\(.range.start.line + 1): \(.message)"
            ] | .[0:10] | join("\n")
          ' 2>/dev/null || true)
          ERRORS="${ERRORS}[stop-gate: pyright] ${ERR_COUNT} strict type error(s):
${PY_SUMMARY}
"
        fi
      fi
    fi
  fi

  # 2. TypeScript tsc --noEmit check (scoped to root tsconfig.json and/or ui/tsconfig.json)
  CHECK_ROOT_TS=0
  CHECK_UI_TS=0
  for f in "${MOD_FILES[@]+"${MOD_FILES[@]}"}"; do
    case "$f" in
      ui/*.ts|ui/*.tsx) CHECK_UI_TS=1 ;;
      *.ts|*.tsx)       CHECK_ROOT_TS=1 ;;
    esac
  done
  if [ "${STOP_GATE_FORCE_TSC:-0}" = "1" ]; then
    CHECK_ROOT_TS=1
    CHECK_UI_TS=1
  fi

  TS_DIRS=()
  [ "$CHECK_ROOT_TS" = "1" ] && [ -f "$REPO_ROOT/tsconfig.json" ] && TS_DIRS+=("$REPO_ROOT")
  [ "$CHECK_UI_TS" = "1" ] && [ -f "$REPO_ROOT/ui/tsconfig.json" ] && TS_DIRS+=("$REPO_ROOT/ui")

  for tsdir in "${TS_DIRS[@]+"${TS_DIRS[@]}"}"; do
    TSC=""
    if [ -x "$tsdir/node_modules/.bin/tsc" ]; then
      TSC="$tsdir/node_modules/.bin/tsc"
    elif command -v tsc >/dev/null 2>&1; then
      TSC=$(command -v tsc)
    fi

    if [ -n "$TSC" ]; then
      TSC_OUT=""
      TSC_RC=0
      TSC_OUT=$(cd "$tsdir" && "$TSC" --noEmit 2>&1) || TSC_RC=$?
      # Ignore broken local dyld/node crash (exit 134/139 or dyld error) so we don't infinite-loop
      if [ "$TSC_RC" -ne 0 ] && [[ "$TSC_OUT" != *"dyld"* ]] && [[ "$TSC_OUT" != *"Library not loaded"* ]]; then
        TSC_TRIM=$(printf '%s\n' "$TSC_OUT" | head -n 15)
        ERRORS="${ERRORS}[stop-gate: tsc ($tsdir)] TypeScript errors:
${TSC_TRIM}
"
      fi
    fi
  done
fi

if [ -n "$ERRORS" ]; then
  # Type errors remain: continue turn without firing premature cmux notification
  TRIMMED=$(printf '%s' "$ERRORS" | head -c 2000)
  jq -n --arg reason "$TRIMMED" '{"decision":"continue","reason":$reason}'
  exit 0
fi

# Clean stop: fire notification and finish
notify_done
echo '{"decision":"stop"}'
