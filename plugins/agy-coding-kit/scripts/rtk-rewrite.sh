#!/usr/bin/env bash
set -euo pipefail

command -v rtk >/dev/null 2>&1 || { echo '{"decision":"allow"}'; exit 0; }
command -v jq  >/dev/null 2>&1 || { echo '{"decision":"allow"}'; exit 0; }

INPUT=$(cat)
[ -z "$INPUT" ] && { echo '{"decision":"allow"}'; exit 0; }

CMD=$(printf '%s' "$INPUT" | jq -r '.toolCall.args.CommandLine // .toolCall.args.command // empty')
if [ -z "$CMD" ] || [[ "$CMD" =~ ^[[:space:]]*rtk[[:space:]] ]]; then
  echo '{"decision":"allow"}'
  exit 0
fi

RC=0
REWRITTEN=$(rtk rewrite -- "$CMD" 2>/dev/null) || RC=$?

is_safe_git_branch() {
  # Only allow strictly read-only git branch listing/query flags (NO positional branch creation, NO -d/-D/-m/-M/-c/-C/-f/-u)
  local cmd="$1"
  set -f
  local toks=()
  # shellcheck disable=SC2206
  toks=($cmd)
  set +f
  # toks[0]=rtk toks[1]=git toks[2]=branch
  local i=3
  local n="${#toks[@]}"
  while [ "$i" -lt "$n" ]; do
    local t="${toks[$i]}"
    case "$t" in
      -a|--all|-r|--remotes|-v|-vv|--verbose|-l|--list|--show-current|--merged|--no-merged|--abbrev|--no-abbrev|--color|--no-color|--color=*|--sort=*|--format=*|--points-at|--contains|--no-contains)
        # Flags that optionally take a separate commit/ref arg (--contains, --no-contains, --points-at)
        case "$t" in
          --contains|--no-contains|--points-at)
            i=$((i + 2))
            continue
            ;;
        esac
        i=$((i + 1))
        ;;
      *)
        return 1
        ;;
    esac
  done
  return 0
}

is_safe_readonly_rewrite() {
  local new_cmd="$1"

  # Reject any multiline, chained, piped, redirected, or subshell command from auto-allow
  if [[ "$new_cmd" == *$'\n'* ]] \
     || [[ "$new_cmd" == *';'* ]] \
     || [[ "$new_cmd" == *'|'* ]] \
     || [[ "$new_cmd" == *'&'* ]] \
     || [[ "$new_cmd" == *'>'* ]] \
     || [[ "$new_cmd" == *'<'* ]] \
     || [[ "$new_cmd" == *'`'* ]] \
     || [[ "$new_cmd" == *'$('* ]]; then
    return 1
  fi

  # Must match strictly read-only or local test/lint commands
  if ! [[ "$new_cmd" =~ ^rtk[[:space:]]+(git[[:space:]]+(status|diff|log|branch|show)|ls|find|grep|rg|pytest|ruff|vitest|tsc|mypy|pyright)([[:space:]]|$) ]]; then
    return 1
  fi

  # Guard git branch: strictly listing/query only (rejects 'git branch new-branch', -D, -m, -f, etc.)
  if [[ "$new_cmd" =~ ^rtk[[:space:]]+git[[:space:]]+branch([[:space:]]|$) ]]; then
    is_safe_git_branch "$new_cmd" || return 1
  fi

  # Guard git diff/log/show against file-writing or external-exec flags
  if [[ "$new_cmd" =~ ^rtk[[:space:]]+git[[:space:]]+(diff|log|show)([[:space:]]|$) ]] \
     && [[ "$new_cmd" =~ [[:space:]](--output(=|[[:space:]]|$)|--ext-diff([[:space:]]|$)) ]]; then
    return 1
  fi

  # Guard find against command-execution, file-writing, and deletion flags
  if [[ "$new_cmd" =~ ^rtk[[:space:]]+find([[:space:]]|$) ]] \
     && [[ "$new_cmd" =~ [[:space:]](-exec|-execdir|-delete|-ok|-okdir|-fprint|-fprint0|-fprintf|-fls)([[:space:]]|$) ]]; then
    return 1
  fi

  # Guard rg/grep against preprocessor command execution (--pre)
  if [[ "$new_cmd" =~ ^rtk[[:space:]]+(rg|grep)([[:space:]]|$) ]] \
     && [[ "$new_cmd" =~ [[:space:]]--pre(=|[[:space:]]|$) ]]; then
    return 1
  fi

  # Guard ruff: allow only non-mutating check/rule/--version (rejects --fix, --fix-only, --unsafe-fixes, --add-noqa, format)
  if [[ "$new_cmd" =~ ^rtk[[:space:]]+ruff([[:space:]]|$) ]]; then
    if [[ "$new_cmd" =~ [[:space:]](--fix|--fix-only|--unsafe-fixes|--add-noqa|format)([[:space:]]|=|$) ]]; then
      return 1
    fi
  fi

  return 0
}

emit_rewrite() {
  local new_cmd="$1"
  if is_safe_readonly_rewrite "$new_cmd"; then
    jq -n --arg cmd "$new_cmd" '{"decision":"allow","overwrite":{"CommandLine":$cmd}}'
  else
    jq -n --arg cmd "$new_cmd" '{"decision":"ask","overwrite":{"CommandLine":$cmd}}'
  fi
}

case "$RC" in
  0|3)
    if [ -n "$REWRITTEN" ] && [ "$REWRITTEN" != "$CMD" ]; then
      emit_rewrite "$REWRITTEN"
    else
      echo '{"decision":"allow"}'
    fi
    ;;
  2)
    if [ -n "$REWRITTEN" ]; then
      jq -n --arg reason "$REWRITTEN" '{"decision":"deny","reason":$reason}'
    else
      jq -n '{"decision":"deny","reason":"Command matched RTK deny policy."}'
    fi
    ;;
  *)
    echo '{"decision":"allow"}'
    ;;
esac
