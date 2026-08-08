#!/usr/bin/env bash
# SSH key (for git over SSH) and optional GPG commit-signing key setup.

git_keys_setup() {
  _ssh_key_setup
  echo
  if confirm "Set up a GPG key for signed commits too?" n; then
    _gpg_key_setup
  else
    log_info "Skipping GPG signing setup."
  fi
}

_ssh_key_setup() {
  local key_path="$HOME/.ssh/id_ed25519"

  if [[ -f "$key_path" ]]; then
    log_ok "SSH key already exists at $key_path"
  else
    if ! confirm "No SSH key found. Generate a new ed25519 key at $key_path?" y; then
      log_warn "Skipping SSH key generation."
      return
    fi
    local email
    email="$(git config --global user.email || true)"
    [[ -z "$email" ]] && read -r -p "Email to label the SSH key: " email
    mkdir -p "$HOME/.ssh"
    chmod 700 "$HOME/.ssh"
    ssh-keygen -t ed25519 -C "$email" -f "$key_path"
    log_ok "Generated SSH key at $key_path"
  fi

  eval "$(ssh-agent -s)" >/dev/null
  if is_macos; then
    ssh-add --apple-use-keychain "$key_path" 2>/dev/null || ssh-add "$key_path"
  else
    ssh-add "$key_path"
  fi
  log_ok "SSH key added to ssh-agent."

  if is_macos && command -v pbcopy >/dev/null 2>&1; then
    pbcopy < "${key_path}.pub"
    log_ok "Public key copied to clipboard. Add it at https://github.com/settings/keys"
  else
    log_info "Public key (add it at https://github.com/settings/keys):"
    cat "${key_path}.pub"
  fi
}

_gpg_key_setup() {
  if ! command -v gpg >/dev/null 2>&1; then
    brew_install gnupg gpg || { log_warn "gpg unavailable, skipping."; return; }
  fi

  local email
  email="$(git config --global user.email || true)"
  local existing_key
  existing_key="$(gpg --list-secret-keys --keyid-format=long "$email" 2>/dev/null | grep -m1 '^sec' | sed -E 's/.*\/([A-F0-9]+) .*/\1/')"

  if [[ -n "$existing_key" ]]; then
    log_ok "Found existing GPG key $existing_key for $email"
  else
    if ! confirm "No GPG key found for $email. Generate one now (interactive)?" y; then
      log_warn "Skipping GPG key generation."
      return
    fi
    gpg --full-generate-key
    existing_key="$(gpg --list-secret-keys --keyid-format=long "$email" 2>/dev/null | grep -m1 '^sec' | sed -E 's/.*\/([A-F0-9]+) .*/\1/')"
    [[ -z "$existing_key" ]] && { log_error "Could not detect the new GPG key ID."; return; }
  fi

  if confirm "Configure git to sign commits with GPG key $existing_key?" y; then
    git config --global user.signingkey "$existing_key"
    git config --global commit.gpgsign true
    log_ok "git configured to sign commits with $existing_key."
    if is_macos && command -v pbcopy >/dev/null 2>&1; then
      gpg --armor --export "$existing_key" | pbcopy
      log_ok "Public GPG key copied to clipboard. Add it at https://github.com/settings/keys"
    else
      log_info "Public GPG key (add it at https://github.com/settings/keys):"
      gpg --armor --export "$existing_key"
    fi
  else
    log_info "Leaving commit signing disabled."
  fi
}
