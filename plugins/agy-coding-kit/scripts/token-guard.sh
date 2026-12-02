#!/usr/bin/env bash
set -euo pipefail

command -v jq >/dev/null 2>&1 || { echo '{"decision":"allow"}'; exit 0; }

INPUT=$(cat)
[ -z "$INPUT" ] && { echo '{"decision":"allow"}'; exit 0; }

TOOL=$(printf '%s' "$INPUT" | jq -r '.toolCall.name // .toolName // .tool // empty')
CMD=$(printf '%s' "$INPUT" | jq -r '.toolCall.args.CommandLine // .toolCall.args.command // empty')

# Collect any path-like arguments across Antigravity file/search tools
PATHS=$(printf '%s' "$INPUT" | jq -r '[
  .toolCall.args.Path,
  .toolCall.args.AbsolutePath,
  .toolCall.args.DirectoryPath,
  .toolCall.args.SearchPath,
  .toolCall.args.SearchDirectory,
  .toolCall.args.TargetFile,
  .toolCall.args.file_path,
  .toolCall.args.path
] | map(select(. != null and . != "")) | .[]' 2>/dev/null || true)

deny() {
  jq -n --arg reason "$1" '{"decision":"deny","reason":$reason}'
  exit 0
}

to_lower() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

strip_quotes() {
  local s="$1"
  s="${s#\"}"
  s="${s%\"}"
  s="${s#\'}"
  s="${s%\'}"
  printf '%s' "$s"
}

is_blocked_path() {
  local raw="$1"
  local p
  p=$(strip_quotes "$raw")
  [ -z "$p" ] && return 1

  # Normalize trailing slash and lowercase (macOS APFS is case-insensitive by default)
  p="${p%/}"
  local lp
  lp=$(to_lower "$p")

  # Safe .env templates are explicitly allowed
  if [[ "$lp" =~ (^|/)\.env\.(example|sample|template)$ ]]; then
    return 1
  fi

  # Lockfiles (e.g. 1.06 MB uv.lock)
  if [[ "$lp" =~ (^|/)(uv\.lock|package-lock\.json|yarn\.lock|pnpm-lock\.yaml|cargo\.lock|poetry\.lock)$ ]]; then
    echo "Blocked lockfile read ($p): inspect pyproject.toml or package.json instead."
    return 0
  fi

  # Vendored / virtual-env / build / cache trees
  if [[ "$lp" =~ (^|/)(\.venv|venv|node_modules|dist|build|__pycache__|\.pytest_cache|\.ruff_cache)(/|$) ]]; then
    echo "Blocked vendored/build/venv tree ($p): avoid wasting context on generated dependencies."
    return 0
  fi

  # Minified bundles
  if [[ "$lp" =~ \.min\.(js|css)$ ]]; then
    echo "Blocked minified bundle ($p): read source files instead."
    return 0
  fi

  # Secret .env files (.env, .env.local, .env.prod, etc.)
  if [[ "$lp" =~ (^|/)\.env($|\.[a-z0-9._-]+$) ]]; then
    echo "Blocked secret environment file ($p): never ingest credentials into model context."
    return 0
  fi

  # Private keys & certificates (public .pub keys remain allowed)
  if [[ "$lp" =~ \.(pem|key|p12|pfx|jks)$ ]] || [[ "$lp" =~ (^|/)(id_rsa|id_ed25519|id_ecdsa|id_dsa)$ ]]; then
    echo "Blocked private key/credential file ($p)."
    return 0
  fi

  return 1
}

# 1. Check file/directory/search tool path arguments
if [ -n "$PATHS" ]; then
  while IFS= read -r target; do
    [ -z "$target" ] && continue
    if reason=$(is_blocked_path "$target"); then
      deny "$reason"
    fi
  done <<< "$PATHS"
fi

# Check a single shell command segment (no ; | & subshell chains)
check_shell_segment() {
  local seg="$1"
  # Strip outer subshell parentheses without breaking function calls like open(".env")
  seg=$(printf '%s' "$seg" | sed -E 's/^[[:space:]]*\(+//; s/\)+[[:space:]]*$//')
  [ -z "$seg" ] && return 0

  # Separate input redirection operator '<' so 'cat<.env' becomes 'cat < .env'
  local spaced
  spaced=$(printf '%s' "$seg" | sed 's/</ < /g')

  # Split without glob expansion (prevents *.py expansion in hook CWD)
  set -f
  local toks=()
  # shellcheck disable=SC2206
  toks=($spaced)
  set +f

  [ "${#toks[@]}" -eq 0 ] && return 0

  # 1. Always check input redirection targets ('< target') regardless of command
  local i=0
  local n="${#toks[@]}"
  while [ "$i" -lt "$n" ]; do
    if [ "${toks[$i]}" = "<" ] && [ $((i + 1)) -lt "$n" ]; then
      local redir_target="${toks[$((i + 1))]}"
      if reason=$(is_blocked_path "$redir_target"); then
        deny "$reason"
      fi
    fi
    i=$((i + 1))
  done

  # 2. Skip leading VAR=val assignments and wrapper commands
  local idx=0
  while [ "$idx" -lt "$n" ]; do
    local w="${toks[$idx]}"
    if [[ "$w" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; then
      idx=$((idx + 1))
      continue
    fi
    case "$w" in
      command|env|exec|sudo|time|nice|nohup|rtk)
        idx=$((idx + 1))
        continue
        ;;
    esac
    break
  done
  [ "$idx" -ge "$n" ] && return 0

  local prog_raw="${toks[$idx]}"
  local prog
  prog=$(basename "$(strip_quotes "$prog_raw")")
  prog=$(to_lower "$prog")
  idx=$((idx + 1))

  # 3. Inspect arguments based on command category
  case "$prog" in
    cat|head|tail|less|more|bat|strings|base64|xxd|hexdump|od|nl|tac|cut|tr|wc|file|pbcopy)
      while [ "$idx" -lt "$n" ]; do
        local tok="${toks[$idx]}"
        idx=$((idx + 1))
        [ "$tok" = "<" ] && continue
        [[ "$tok" == -* ]] && continue
        if reason=$(is_blocked_path "$tok"); then
          deny "$reason"
        fi
      done
      ;;
    sed|awk|gawk|jq|yq)
      # Skip the first positional script/filter expression unless -f/-e already supplied it
      local saw_expr=0
      while [ "$idx" -lt "$n" ]; do
        local tok="${toks[$idx]}"
        idx=$((idx + 1))
        [ "$tok" = "<" ] && continue
        case "$tok" in
          -e|-f|--expression|--file|--from-file)
            saw_expr=1
            # Consume next arg (and if -f/--file/--from-file, check if script file itself is blocked)
            if [ "$idx" -lt "$n" ]; then
              if [ "$tok" = "-f" ] || [ "$tok" = "--file" ] || [ "$tok" = "--from-file" ]; then
                if reason=$(is_blocked_path "${toks[$idx]}"); then
                  deny "$reason"
                fi
              fi
              idx=$((idx + 1))
            fi
            continue
            ;;
          --file=*|--from-file=*)
            saw_expr=1
            if reason=$(is_blocked_path "${tok#*=}"); then
              deny "$reason"
            fi
            continue
            ;;
          -f?*)
            saw_expr=1
            if reason=$(is_blocked_path "${tok#-f}"); then
              deny "$reason"
            fi
            continue
            ;;
          --slurpfile|--rawfile)
            if [ $((idx + 1)) -lt "$n" ]; then
              if reason=$(is_blocked_path "${toks[$((idx + 1))]}"); then
                deny "$reason"
              fi
            fi
            idx=$((idx + 2))
            continue
            ;;
          --arg|--argjson|-v)
            idx=$((idx + 2))
            continue
            ;;
          -*)
            continue
            ;;
        esac
        if [ "$saw_expr" -eq 0 ]; then
          saw_expr=1
          continue
        fi
        if reason=$(is_blocked_path "$tok"); then
          deny "$reason"
        fi
      done
      ;;
    grep|egrep|fgrep|rg|ag)
      # Parse flags accurately so search PATTERN (e.g. 'rg build src/') is NOT mistaken for a blocked path
      local saw_pat=0
      while [ "$idx" -lt "$n" ]; do
        local tok="${toks[$idx]}"
        idx=$((idx + 1))
        [ "$tok" = "<" ] && continue
        case "$tok" in
          -e|--regexp)
            saw_pat=1
            [ "$idx" -lt "$n" ] && idx=$((idx + 1))
            continue
            ;;
          --regexp=*)
            saw_pat=1
            continue
            ;;
          -f|--file)
            saw_pat=1
            if [ "$idx" -lt "$n" ]; then
              if reason=$(is_blocked_path "${toks[$idx]}"); then
                deny "$reason"
              fi
              idx=$((idx + 1))
            fi
            continue
            ;;
          --file=*)
            saw_pat=1
            if reason=$(is_blocked_path "${tok#*=}"); then
              deny "$reason"
            fi
            continue
            ;;
          -f?*)
            saw_pat=1
            if reason=$(is_blocked_path "${tok#-f}"); then
              deny "$reason"
            fi
            continue
            ;;
          -m|-A|-B|-C|-g|-t|-T|--glob|--iglob|--type|--type-not|--max-count|--max-depth|--context|--after-context|--before-context)
            [ "$idx" -lt "$n" ] && idx=$((idx + 1))
            continue
            ;;
          --)
            # Next positional is pattern if not seen yet, rest are paths
            continue
            ;;
          -*)
            continue
            ;;
        esac
        if [ "$saw_pat" -eq 0 ]; then
          saw_pat=1
          continue
        fi
        if reason=$(is_blocked_path "$tok"); then
          deny "$reason"
        fi
      done
      ;;
    python|python3|node|perl|ruby)
      # Allow executing .venv/bin/python -m ..., but block inline scripts reading secret/lockfile paths
      local seg_lower seg_sanitized
      seg_lower=$(to_lower "$seg")
      if [[ "$seg_lower" =~ [[:space:]](-c|-e)([[:space:]\'\"]|$) ]]; then
        seg_sanitized=$(printf '%s' "$seg_lower" | sed -E 's/\.env\.(example|sample|template)([^a-z0-9._-]|$)/SAFE_ENV_TEMPLATE\2/g')
        if [[ "$seg_sanitized" =~ [\'\"/](uv\.lock|package-lock\.json|yarn\.lock|pnpm-lock\.yaml|cargo\.lock|poetry\.lock|id_rsa|id_ed25519|id_ecdsa|id_dsa)[\'\"\)] ]] \
           || [[ "$seg_sanitized" =~ [\'\"][^[:space:]\'\"]*\.(pem|key|p12|pfx|jks)[\'\"] ]]; then
          deny "Blocked inline script reading secret or lockfile."
        fi
        if [[ "$seg_sanitized" =~ [\'\"/]\.env([\'\"\)]|\.[a-z0-9._-]+[\'\"\)]) ]]; then
          deny "Blocked inline script reading secret .env file."
        fi
      fi
      ;;
  esac
}

# 2. Check run_command for shell reads of blocked lockfiles/secrets/trees
if [ "$TOOL" = "run_command" ] || [ -n "$CMD" ]; then
  # Explicitly permit ONLY single, unchained safe git status/add/restore/diff --stat/ls-files/check-ignore
  if [[ "$CMD" != *$'\n'* ]] \
     && [[ "$CMD" != *';'* ]] \
     && [[ "$CMD" != *'|'* ]] \
     && [[ "$CMD" != *'&'* ]] \
     && [[ "$CMD" != *'>'* ]] \
     && [[ "$CMD" != *'<'* ]] \
     && [[ "$CMD" != *'`'* ]] \
     && [[ "$CMD" != *'$('* ]]; then
    if [[ "$CMD" =~ ^[[:space:]]*(rtk[[:space:]]+)?git[[:space:]]+(status|add|restore|ls-files|check-ignore)([[:space:]]|$) ]] \
       || [[ "$CMD" =~ ^[[:space:]]*(rtk[[:space:]]+)?git[[:space:]]+diff[[:space:]]+.*--stat([[:space:]]|$) ]]; then
      echo '{"decision":"allow"}'
      exit 0
    fi
  fi

  # Check full command for inline interpreter scripts BEFORE splitting on ';'
  # (prevents semicolons inside `python3 -c 'import os; open(".env")'` from bypassing the check)
  CMD_LOWER=$(to_lower "$CMD")
  INLINE_INTERP_RE='(^|[[:space:];|&(`])([a-z0-9_./-]*/)?(python|python3|node|perl|ruby)[[:space:]]+([^[:space:]]+[[:space:]]+)*(-c|-e)([[:space:]'\''"]|$)'
  if [[ "$CMD_LOWER" =~ $INLINE_INTERP_RE ]]; then
    CMD_SANITIZED=$(printf '%s' "$CMD_LOWER" | sed -E 's/\.env\.(example|sample|template)([^a-z0-9._-]|$)/SAFE_ENV_TEMPLATE\2/g')
    if [[ "$CMD_SANITIZED" =~ [\'\"/](uv\.lock|package-lock\.json|yarn\.lock|pnpm-lock\.yaml|cargo\.lock|poetry\.lock|id_rsa|id_ed25519|id_ecdsa|id_dsa)[\'\"\)] ]] \
       || [[ "$CMD_SANITIZED" =~ [\'\"][^[:space:]\'\"]*\.(pem|key|p12|pfx|jks)[\'\"] ]]; then
      deny "Blocked inline script reading secret or lockfile."
    fi
    if [[ "$CMD_SANITIZED" =~ [\'\"/]\.env([\'\"\)]|\.[a-z0-9._-]+[\'\"\)]) ]]; then
      deny "Blocked inline script reading secret .env file."
    fi
  fi

  # Split compound commands, pipelines, and command substitutions into segments (preserve function parens inside quotes)
  SEGMENTS=$(printf '%s\n' "$CMD" | sed -E 's/\$\(/\n/g; s/[;|&`]/\n/g')
  while IFS= read -r seg; do
    [ -z "$seg" ] && continue
    check_shell_segment "$seg"
  done <<< "$SEGMENTS"
fi

echo '{"decision":"allow"}'
