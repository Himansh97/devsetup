#!/usr/bin/env bash
# Repo bootstrap: fresh init with .gitignore, or clone an existing repo.

# git_repo_init <path>
git_repo_init() {
  local path="${1:-.}"
  mkdir -p "$path"

  if [[ -d "$path/.git" ]]; then
    log_warn "$path is already a git repo, skipping init."
  else
    git -C "$path" init
    log_ok "Initialized empty git repo at $path"
  fi

  if [[ ! -f "$path/.gitignore" ]]; then
    local type
    type="$(detect_project_type "$path")"
    local template="$DEVSETUP_DIR/templates/gitignore-general"
    case "$type" in
      node)   template="$DEVSETUP_DIR/templates/gitignore-node" ;;
      python) template="$DEVSETUP_DIR/templates/gitignore-python" ;;
    esac
    cp "$template" "$path/.gitignore"
    log_ok "Added .gitignore ($type) to $path"
  fi

  if [[ -n "$(git -C "$path" status --porcelain 2>/dev/null)" ]] && \
     ! git -C "$path" rev-parse HEAD >/dev/null 2>&1; then
    if confirm "Create an initial commit in $path?" y; then
      git -C "$path" add .gitignore
      git -C "$path" commit -m "Initial commit"
      log_ok "Created initial commit."
    fi
  fi
}

# git_repo_clone <url> [dir]
git_repo_clone() {
  local url="$1"
  local dir="${2:-}"
  if [[ -z "$url" ]]; then
    log_error "Usage: setup git clone <url> [dir]"
    return 1
  fi
  git clone "$url" ${dir:+"$dir"}
  log_ok "Cloned $url${dir:+ into $dir}"
}
