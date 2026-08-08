#!/usr/bin/env bash
# Shared helpers for devsetup scripts. Meant to be sourced, not executed.

COLOR_RED=$'\033[0;31m'
COLOR_GREEN=$'\033[0;32m'
COLOR_YELLOW=$'\033[0;33m'
COLOR_BLUE=$'\033[0;34m'
COLOR_RESET=$'\033[0m'

log_info()  { printf '%s[info]%s %s\n'  "$COLOR_BLUE"   "$COLOR_RESET" "$1"; }
log_ok()    { printf '%s[ok]%s   %s\n'  "$COLOR_GREEN"  "$COLOR_RESET" "$1"; }
log_warn()  { printf '%s[warn]%s %s\n'  "$COLOR_YELLOW" "$COLOR_RESET" "$1"; }
log_error() { printf '%s[error]%s %s\n' "$COLOR_RED"    "$COLOR_RESET" "$1" >&2; }

# confirm "Question text" [default(y/n)]
confirm() {
  local prompt="$1"
  local default="${2:-n}"
  local hint="y/N"
  [[ "$default" == "y" ]] && hint="Y/n"
  local reply
  read -r -p "$prompt [$hint] " reply
  reply="${reply:-$default}"
  [[ "$reply" =~ ^[Yy]$ ]]
}

is_macos() { [[ "$(uname -s)" == "Darwin" ]]; }

ensure_brew() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi
  if ! is_macos; then
    log_error "Homebrew not found and auto-install is only supported on macOS. Install the required tools manually."
    return 1
  fi
  if ! confirm "Homebrew is not installed but is needed to install packages. Install it now?" y; then
    return 1
  fi
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
}

# brew_install <formula> [command-to-check]
brew_install() {
  local formula="$1"
  local check_cmd="${2:-$1}"
  if command -v "$check_cmd" >/dev/null 2>&1; then
    log_ok "$check_cmd already installed"
    return 0
  fi
  ensure_brew || return 1
  log_info "Installing $formula via Homebrew..."
  brew install "$formula"
}

# detect_project_type <path> — echoes one of: node python ruby go rust php unknown
detect_project_type() {
  local dir="$1"
  if   [[ -f "$dir/package.json" ]]; then echo node
  elif [[ -f "$dir/requirements.txt" || -f "$dir/pyproject.toml" || -f "$dir/Pipfile" ]]; then echo python
  elif [[ -f "$dir/Gemfile" ]]; then echo ruby
  elif [[ -f "$dir/go.mod" ]]; then echo go
  elif [[ -f "$dir/Cargo.toml" ]]; then echo rust
  elif [[ -f "$dir/composer.json" ]]; then echo php
  else echo unknown
  fi
}
