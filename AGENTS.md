# AGENTS.md

## Purpose

This repository is a portable zsh dotfiles setup derived from the user's Fedora WSL shell environment. Its job is to preserve the existing prompt and plugin experience while staying easy to install on Fedora, Arch, Ubuntu, Debian, and WSL.

## Guardrails

- Keep `zsh` as the primary shell.
- Keep Oh My Zsh as the framework.
- Keep Powerlevel10k as the default theme.
- Keep Spaceship available as an optional backup theme.
- Preserve the current plugin set unless the user explicitly wants changes:
  - `git`
  - `zsh-autosuggestions`
  - `zsh-syntax-highlighting`
- Prefer portable shell logic over machine-specific paths.
- Do not add caches, histories, compiled `*.zwc` files, nested `.git` directories, or secrets.
- Prefer minimal, high-confidence changes over cleverness.

## Installer expectations

- `install.sh` should stay idempotent or close to it.
- It should support `apt`, `dnf`, and `pacman`.
- It should copy repo-owned config into the user's home directory and sync the vendored Oh My Zsh custom assets into `~/.oh-my-zsh/custom`.
- It may attempt to change the default shell to `zsh`, but must not fail the install if that step cannot be completed automatically.

## Testing guidance

- Run `bash -n install.sh`.
- Run `zsh -n zsh/.zshrc`.
- Review the generated file layout with `find` or `tree`.
- If testing on Linux or WSL, run `./install.sh` twice to confirm reruns are safe.
- Avoid destructive cleanup outside the repo and the specific home-directory files owned by this setup.
