#!/usr/bin/env bash
# Global git configuration: identity, defaults, aliases.

git_config_setup() {
  log_info "Configuring global git settings..."

  local current_name current_email
  current_name="$(git config --global user.name || true)"
  current_email="$(git config --global user.email || true)"

  if [[ -z "$current_name" ]]; then
    read -r -p "Git user.name: " current_name
    git config --global user.name "$current_name"
  else
    log_ok "user.name already set to '$current_name'"
  fi

  if [[ -z "$current_email" ]]; then
    read -r -p "Git user.email: " current_email
    git config --global user.email "$current_email"
  else
    log_ok "user.email already set to '$current_email'"
  fi

  git config --global init.defaultBranch main
  git config --global pull.rebase false
  git config --global core.autocrlf input

  if ! git config --global core.editor >/dev/null; then
    git config --global core.editor "vim"
  fi

  # Sane, non-destructive aliases
  git config --global alias.co checkout
  git config --global alias.br branch
  git config --global alias.st status
  git config --global alias.last "log -1 HEAD"
  git config --global alias.lg "log --oneline --graph --decorate --all"

  log_ok "Global git config set (name, email, default branch=main, aliases)."
}
