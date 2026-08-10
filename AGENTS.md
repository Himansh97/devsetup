# AGENTS.md — devsetup

Canonical brief for any coding agent working in this repo. Codex reads this file
directly; `CLAUDE.md` imports it so Claude Code reads the same content. **Edit this
file, never `CLAUDE.md`.**

## What this is

A shell CLI that automates local development and git setup on a new machine: git config,
SSH/GPG keys, `gh` authentication, repo init and clone, and dependency detection for the
project it lands in. Standalone — not part of CareerOS.

## Non-negotiables

1. **Never overwrite existing developer config without asking.** This tool touches
   `~/.gitconfig`, `~/.ssh/` and shell profiles. Detect, report, and confirm before
   changing anything already present.
2. **Never print or log secrets.** Keys and tokens pass through this tool; they must not
   reach stdout, a log file, or the shell history.
3. **Never add a `Co-Authored-By: Claude` trailer to commits.**

## How to run it

```bash
./devsetup --help
shellcheck *.sh        # keep it clean
```

Test against a scratch directory or a throwaway account first — the failure mode is
someone's real git identity or SSH config, which is expensive to undo.

## Conventions

- POSIX-compatible shell; no bashisms unless the shebang says `bash`.
- Every destructive step is idempotent and re-runnable.
- Branches: `feature/<short-description>`, `fix/<short-description>`.
