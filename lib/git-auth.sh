#!/usr/bin/env bash
# GitHub CLI install + auth.

git_auth_setup() {
  if ! command -v gh >/dev/null 2>&1; then
    brew_install gh || { log_error "Could not install GitHub CLI."; return 1; }
  else
    log_ok "GitHub CLI already installed."
  fi

  if gh auth status >/dev/null 2>&1; then
    log_ok "gh is already authenticated."
    return 0
  fi

  if confirm "gh is not authenticated. Run 'gh auth login' now?" y; then
    gh auth login
  else
    log_warn "Skipping gh authentication."
  fi
}
