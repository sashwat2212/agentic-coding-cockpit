#!/usr/bin/env bash
set -euo pipefail

command -v jq >/dev/null 2>&1 || { echo '{}'; exit 0; }

INPUT=$(cat)
[ -z "$INPUT" ] && { echo '{}'; exit 0; }

FILE=$(printf '%s' "$INPUT" | jq -r '
  .toolCall.args.Path
  // .toolCall.args.TargetFile
  // .toolCall.args.file_path
  // .toolCall.args.path
  // empty
')
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // .workspaceRoot // empty')

# Resolve relative FILE against CWD if needed
if [ -n "$FILE" ] && [[ "$FILE" != /* ]] && [ -n "$CWD" ]; then
  FILE="${CWD%/}/$FILE"
fi

if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
  echo '{}'
  exit 0
fi

FILE_DIR=$(dirname "$FILE")
# Always cd into workspace / file directory first (prevents plugin-CWD trap)
if [ -n "$CWD" ] && [ -d "$CWD" ]; then
  cd "$CWD"
else
  cd "$FILE_DIR"
fi

REPO_ROOT=$(git -C "$FILE_DIR" rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$REPO_ROOT"

# Skip virtualenvs and bundled/generated trees
case "$FILE" in
  */.venv/*|*/venv/*|*/node_modules/*|*/_bundled/*)
    echo '{}'
    exit 0
    ;;
esac

DIAG=""

case "$FILE" in
  *.py)
    RUFF=""
    if [ -x "$REPO_ROOT/.venv/bin/ruff" ]; then
      RUFF="$REPO_ROOT/.venv/bin/ruff"
    elif command -v ruff >/dev/null 2>&1; then
      RUFF=$(command -v ruff)
    fi

    if [ -n "$RUFF" ]; then
      OUT=""
      RC=0
      # --force-exclude respects pyproject.toml extend-exclude (e.g. dasv benchmarks/planted_vulns)
      OUT=$("$RUFF" check --no-fix --force-exclude --output-format concise "$FILE" 2>&1) || RC=$?
      if [ "$RC" -ne 0 ] && [ -n "$OUT" ]; then
        DIAG="File saved, but [quality-gate: ruff] found lint issues in $FILE:
$(printf '%s\n' "$OUT" | head -n 30)"
      fi
    fi
    ;;
  *.ts|*.tsx|*.js|*.jsx)
    AST_GREP=""
    if command -v ast-grep >/dev/null 2>&1; then
      AST_GREP=$(command -v ast-grep)
    elif command -v sg >/dev/null 2>&1; then
      AST_GREP=$(command -v sg)
    fi

    if [ -n "$AST_GREP" ]; then
      SG_DIR=""
      if [ -f "$REPO_ROOT/sgconfig.yml" ]; then
        SG_DIR="$REPO_ROOT"
      elif [ -f "$REPO_ROOT/ui/sgconfig.yml" ]; then
        SG_DIR="$REPO_ROOT/ui"
      fi
      if [ -n "$SG_DIR" ]; then
        OUT=""
        RC=0
        OUT=$(cd "$SG_DIR" && "$AST_GREP" scan --color never "$FILE" 2>&1) || RC=$?
        if [ "$RC" -ne 0 ] && [ -n "$OUT" ]; then
          DIAG="File saved, but [quality-gate: ast-grep] found issues in $FILE:
$(printf '%s\n' "$OUT" | head -n 30)"
        fi
      fi
    fi
    ;;
esac

if [ -n "$DIAG" ]; then
  TRIMMED=$(printf '%s' "$DIAG" | head -c 2000)
  jq -n --arg msg "$TRIMMED" '{"overwriteResult": $msg}'
else
  echo '{}'
fi
