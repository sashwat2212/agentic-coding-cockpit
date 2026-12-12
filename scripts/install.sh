#!/usr/bin/env bash
set -euo pipefail

# Portable, idempotent installer for agentic-coding-cockpit.
# Usage:
#   ./scripts/install.sh                  # Full install (packages + upstream packs + plugin + skills + configs)
#   ./scripts/install.sh --skip-packages  # Only install local plugin, custom skills, and config files (offline)
#   ./scripts/install.sh --skip-upstream  # Skip upstream third-party skill/plugin clones
#   ./scripts/install.sh --link           # Symlink managed plugin/skill files instead of copying
#   ./scripts/install.sh --dry-run        # Print planned actions without modifying the system
#   ./scripts/install.sh --force          # Overwrite existing user JSON settings templates

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)

DRY_RUN=0
SKIP_PACKAGES=0
SKIP_UPSTREAM=0
USE_LINK=0
FORCE=0

for arg in "$@"; do
  case "$arg" in
    --dry-run)       DRY_RUN=1 ;;
    --skip-packages) SKIP_PACKAGES=1; SKIP_UPSTREAM=1 ;;
    --skip-upstream) SKIP_UPSTREAM=1 ;;
    --link)          USE_LINK=1 ;;
    --force)         FORCE=1 ;;
    -h|--help)
      sed -n '3,11p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

log() {
  printf '[cockpit] %s\n' "$*"
}

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

install_file() {
  local src="$1"
  local dst="$2"
  local mode="${3:-0644}"
  local overwrite="${4:-1}"
  local allow_link="${5:-1}"

  if [ -e "$dst" ] && [ "$overwrite" -eq 0 ] && [ "$FORCE" -eq 0 ]; then
    log "Keeping existing $dst (pass --force to overwrite)"
    return 0
  fi

  run_cmd mkdir -p "$(dirname "$dst")"

  if [ "$USE_LINK" -eq 1 ] && [ "$allow_link" -eq 1 ]; then
    if [ -L "$dst" ] && [ "$src" -ef "$dst" ]; then
      log "Already linked $dst"
      return 0
    fi
    run_cmd ln -sfn "$src" "$dst"
    log "Linked $dst -> $src"
    return 0
  fi

  # Handle pre-existing symlinks safely: never crash with "are identical" or write through foreign symlinks
  if [ -L "$dst" ]; then
    run_cmd rm -f "$dst"
  elif [ -e "$dst" ] && [ "$src" -ef "$dst" ]; then
    log "Already identical $dst"
    return 0
  fi

  run_cmd cp "$src" "$dst"
  run_cmd chmod "$mode" "$dst"
  log "Installed $dst"
}

install_upstream_git_repo() {
  local name="$1"
  local url="$2"
  local dst="$3"

  if [ -d "$dst/.git" ]; then
    log "Updating upstream $name ($dst)..."
    run_cmd git -C "$dst" pull --ff-only --quiet || log "Warning: failed to update $name; keeping existing checkout."
  elif [ -e "$dst" ]; then
    log "Keeping existing non-git directory $dst"
  else
    log "Cloning upstream $name from $url..."
    run_cmd mkdir -p "$(dirname "$dst")"
    run_cmd git clone --depth 1 "$url" "$dst" || log "Warning: failed to clone $name ($url) — install manually if needed."
  fi
}

link_discovered_skills() {
  local src_root="$1"
  local skills_dst="$2"
  [ -d "$src_root" ] || return 0

  while IFS= read -r skill_md; do
    local skill_dir skill_name target_dir
    skill_dir=$(dirname "$skill_md")
    skill_name=$(basename "$skill_dir")
    target_dir="$skills_dst/$skill_name"
    # Never overwrite custom cockpit skills or existing user skills
    if [ -e "$target_dir" ] || [ -L "$target_dir" ]; then
      continue
    fi
    run_cmd ln -sfn "$skill_dir" "$target_dir"
    log "Linked upstream skill $skill_name"
  done < <(find "$src_root" -maxdepth 4 -name 'SKILL.md' -not -path '*/.git/*' | sort)
}

# 1. Optional Homebrew & npm CLI stack
if [ "$SKIP_PACKAGES" -eq 0 ]; then
  if command -v brew >/dev/null 2>&1; then
    BREW_FORMULAE=(
      lazygit
      yazi
      eza
      bat
      ripgrep
      fzf
      zoxide
      starship
      direnv
      jq
      ast-grep
      rtk
      worktrunk
      beads
      git-delta
    )
    log "Checking Homebrew CLI formulae..."
    for pkg in "${BREW_FORMULAE[@]}"; do
      if brew list --formula "$pkg" >/dev/null 2>&1; then
        log "Already installed (brew): $pkg"
      else
        run_cmd brew install "$pkg" || log "Warning: optional brew formula '$pkg' failed — install manually if needed."
      fi
    done

    # OpenCode v2 (tap: anomalyco/tap)
    if brew list --formula anomalyco/tap/opencode-v2 >/dev/null 2>&1 || command -v opencode >/dev/null 2>&1; then
      log "Already installed (brew): opencode"
    else
      run_cmd brew tap anomalyco/tap || true
      run_cmd brew install anomalyco/tap/opencode-v2 || log "Warning: optional opencode-v2 install failed — install manually if needed."
    fi

    # cmux terminal multiplexer cask
    if brew list --cask cmux >/dev/null 2>&1 || command -v cmux >/dev/null 2>&1; then
      log "Already installed (brew cask): cmux"
    else
      run_cmd brew install --cask cmux || log "Warning: optional brew cask 'cmux' failed — install manually if needed."
    fi
  else
    log "Homebrew not found; skipping brew packages."
  fi

  if command -v npm >/dev/null 2>&1; then
    NPM_PKGS=(
      agent-browser
      context-mode
      ctx7
      repomix
      @google/gemini-cli
    )
    log "Checking global npm packages..."
    for pkg in "${NPM_PKGS[@]}"; do
      if npm list -g --depth=0 "$pkg" >/dev/null 2>&1; then
        log "Already installed (npm -g): $pkg"
      else
        run_cmd npm install -g "$pkg" || log "Warning: optional npm package '$pkg' failed — install manually if needed."
      fi
    done
  else
    log "npm not found; skipping npm packages."
  fi
else
  log "Skipping Homebrew/npm package installation (--skip-packages)."
fi

# 2. Install Antigravity plugin: plugins/agy-coding-kit
PLUGIN_DST="$HOME/.gemini/config/plugins/agy-coding-kit"
run_cmd mkdir -p "$PLUGIN_DST/scripts"
install_file "$REPO_ROOT/plugins/agy-coding-kit/plugin.json" "$PLUGIN_DST/plugin.json" 0644 1 1
install_file "$REPO_ROOT/plugins/agy-coding-kit/hooks.json"  "$PLUGIN_DST/hooks.json"  0644 1 1
for script in "$REPO_ROOT"/plugins/agy-coding-kit/scripts/*.sh; do
  base=$(basename "$script")
  install_file "$script" "$PLUGIN_DST/scripts/$base" 0755 1 1
done

if command -v agy >/dev/null 2>&1; then
  log "Validating agy-coding-kit plugin..."
  run_cmd agy plugin validate --strict "$PLUGIN_DST"
  run_cmd agy plugin enable agy-coding-kit || true
fi

# 3. Install all custom skills into ~/.agents/skills/
SKILLS_DST="$HOME/.agents/skills"
run_cmd mkdir -p "$SKILLS_DST"
for skill_dir in "$REPO_ROOT"/skills/*; do
  [ -d "$skill_dir" ] || continue
  skill_name=$(basename "$skill_dir")
  if [ -f "$skill_dir/SKILL.md" ]; then
    install_file "$skill_dir/SKILL.md" "$SKILLS_DST/$skill_name/SKILL.md" 0644 1 1
  fi
done

# 4. Install Antigravity & OpenCode configs (never symlink user-editable templates)
install_file "$REPO_ROOT/config/antigravity/skills.json" "$HOME/.gemini/config/skills.json" 0644 0 0
install_file "$REPO_ROOT/config/antigravity-cli/settings.template.json" "$HOME/.gemini/antigravity-cli/settings.json" 0644 0 0
install_file "$REPO_ROOT/config/opencode/opencode.json" "$HOME/.config/opencode/opencode.json" 0644 0 0
install_file "$REPO_ROOT/config/opencode/plugins/token-guard.ts" "$HOME/.config/opencode/plugins/token-guard.ts" 0644 1 1

# 5. Optional upstream third-party skills & plugins (never vendored in this repo)
if [ "$SKIP_UPSTREAM" -eq 0 ]; then
  if command -v git >/dev/null 2>&1; then
    UPSTREAM_DIR="$HOME/.agents/upstream"
    install_upstream_git_repo "trailofbits/skills" "https://github.com/trailofbits/skills.git" "$UPSTREAM_DIR/trailofbits-skills"
    install_upstream_git_repo "caveman"            "https://github.com/JuliusBrussee/caveman.git" "$UPSTREAM_DIR/caveman"
    if [ "$DRY_RUN" -eq 0 ]; then
      link_discovered_skills "$UPSTREAM_DIR/trailofbits-skills" "$SKILLS_DST"
      link_discovered_skills "$UPSTREAM_DIR/caveman" "$SKILLS_DST"
    else
      printf '[dry-run] link discovered SKILL.md directories from %s into %s\n' "$UPSTREAM_DIR" "$SKILLS_DST"
    fi

    PLUGINS_DIR="$HOME/.gemini/config/plugins"
    install_upstream_git_repo "superpowers"          "https://github.com/obra/superpowers.git" "$PLUGINS_DIR/superpowers"
    install_upstream_git_repo "compound-engineering" "https://github.com/EveryInc/compound-engineering-plugin.git" "$PLUGINS_DIR/compound-engineering"
    if command -v agy >/dev/null 2>&1; then
      run_cmd agy plugin enable superpowers || true
      run_cmd agy plugin enable compound-engineering || true
    fi
  else
    log "git not found; skipping upstream third-party skill/plugin clones."
  fi
else
  log "Skipping upstream third-party skill/plugin installation (--skip-upstream / --skip-packages)."
fi

cat <<'EOF'

[cockpit] Installation complete.

Next steps:
  1. Append or source config/shell/zshrc.snippet in your ~/.zshrc:
       source "$HOME/projects/agentic-coding-cockpit/config/shell/zshrc.snippet"
  2. Put any optional $0 BYOK overflow API keys in ~/.zshrc.local (never commit).
  3. Verify hooks and configs locally:
       bash tests/verify-hooks.sh
EOF
