#!/usr/bin/env bash
# Detect a project's type from its files and install its dependencies.

# local_deps_setup [path]
local_deps_setup() {
  local dir="${1:-.}"
  if [[ ! -d "$dir" ]]; then
    log_error "No such directory: $dir"
    return 1
  fi

  local type
  type="$(detect_project_type "$dir")"
  log_info "Detected project type: $type"

  case "$type" in
    node)   _setup_node "$dir" ;;
    python) _setup_python "$dir" ;;
    ruby)   _setup_ruby "$dir" ;;
    go)     _setup_go "$dir" ;;
    rust)   _setup_rust "$dir" ;;
    php)    _setup_php "$dir" ;;
    unknown)
      log_warn "Could not detect a known project type in $dir (looked for package.json, requirements.txt/pyproject.toml, Gemfile, go.mod, Cargo.toml, composer.json)."
      ;;
  esac
}

_setup_node() {
  local dir="$1"
  brew_install node node || return 1

  local manager=npm
  [[ -f "$dir/pnpm-lock.yaml" ]] && manager=pnpm
  [[ -f "$dir/yarn.lock" ]] && manager=yarn

  if [[ "$manager" != npm ]] && ! command -v "$manager" >/dev/null 2>&1; then
    brew_install "$manager" "$manager" || return 1
  fi

  log_info "Installing node dependencies with $manager..."
  (cd "$dir" && "$manager" install)
  log_ok "Node dependencies installed."
}

_setup_python() {
  local dir="$1"
  brew_install python3 python3 || return 1

  if [[ -f "$dir/pyproject.toml" ]] && grep -q '\[tool.poetry\]' "$dir/pyproject.toml" 2>/dev/null; then
    brew_install poetry poetry || return 1
    log_info "Installing python dependencies with poetry..."
    (cd "$dir" && poetry install)
  else
    if [[ ! -d "$dir/.venv" ]]; then
      log_info "Creating virtualenv at $dir/.venv"
      python3 -m venv "$dir/.venv"
    fi
    if [[ -f "$dir/requirements.txt" ]]; then
      log_info "Installing python dependencies with pip..."
      "$dir/.venv/bin/pip" install --upgrade pip
      "$dir/.venv/bin/pip" install -r "$dir/requirements.txt"
    fi
  fi
  log_ok "Python dependencies installed."
}

_setup_ruby() {
  local dir="$1"
  brew_install ruby ruby || return 1
  if ! command -v bundle >/dev/null 2>&1; then
    gem install bundler
  fi
  log_info "Installing ruby dependencies with bundler..."
  (cd "$dir" && bundle install)
  log_ok "Ruby dependencies installed."
}

_setup_go() {
  local dir="$1"
  brew_install go go || return 1
  log_info "Downloading go modules..."
  (cd "$dir" && go mod download)
  log_ok "Go modules downloaded."
}

_setup_rust() {
  local dir="$1"
  if ! command -v cargo >/dev/null 2>&1; then
    brew_install rustup-init rustup-init || return 1
    rustup-init -y
    # shellcheck disable=SC1090
    source "$HOME/.cargo/env"
  fi
  log_info "Building rust project..."
  (cd "$dir" && cargo build)
  log_ok "Rust dependencies built."
}

_setup_php() {
  local dir="$1"
  brew_install php php || return 1
  brew_install composer composer || return 1
  log_info "Installing php dependencies with composer..."
  (cd "$dir" && composer install)
  log_ok "PHP dependencies installed."
}
