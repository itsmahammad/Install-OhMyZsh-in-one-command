#!/usr/bin/env bash

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSH_DIR="$REPO_DIR/zsh"
CUSTOM_DIR="$REPO_DIR/oh-my-zsh-custom"
OH_MY_ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
OH_MY_ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$OH_MY_ZSH_DIR/custom}"

log() {
  printf '[dotfiles] %s\n' "$*"
}

warn() {
  printf '[dotfiles] warning: %s\n' "$*" >&2
}

have() {
  command -v "$1" >/dev/null 2>&1
}

require_sudo() {
  if have sudo; then
    sudo "$@"
  else
    "$@"
  fi
}

detect_pkg_manager() {
  if have apt-get; then
    echo apt
    return
  fi

  if have dnf; then
    echo dnf
    return
  fi

  if have pacman; then
    echo pacman
    return
  fi

  echo unsupported
}

package_exists() {
  local manager="$1"
  local package_name="$2"

  case "$manager" in
    apt)
      apt-cache show "$package_name" >/dev/null 2>&1
      ;;
    dnf)
      dnf info "$package_name" >/dev/null 2>&1
      ;;
    pacman)
      pacman -Si "$package_name" >/dev/null 2>&1
      ;;
    *)
      return 1
      ;;
  esac
}

install_packages_for_manager() {
  local manager="$1"
  shift
  local packages=("$@")

  case "$manager" in
    apt)
      require_sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "${packages[@]}"
      ;;
    dnf)
      require_sudo dnf install -y "${packages[@]}"
      ;;
    pacman)
      require_sudo pacman -S --noconfirm --needed "${packages[@]}"
      ;;
  esac
}

install_package_candidates() {
  local manager="$1"
  shift
  local package_group
  local chosen_packages=()
  local package_name

  for package_group in "$@"; do
    local found=false
    IFS='|' read -r -a candidates <<< "$package_group"

    for package_name in "${candidates[@]}"; do
      if package_exists "$manager" "$package_name"; then
        chosen_packages+=("$package_name")
        found=true
        break
      fi
    done

    if [[ "$found" == false ]]; then
      warn "Skipping unavailable package group: $package_group"
    fi
  done

  if [[ "${#chosen_packages[@]}" -gt 0 ]]; then
    log "Installing packages with $manager: ${chosen_packages[*]}"
    install_packages_for_manager "$manager" "${chosen_packages[@]}"
  fi
}

install_packages() {
  local manager
  manager="$(detect_pkg_manager)"

  case "$manager" in
    apt)
      log "Updating apt package index"
      require_sudo apt-get update
      install_package_candidates "$manager" \
        "zsh" \
        "git" \
        "curl" \
        "wget" \
        "unzip" \
        "fzf" \
        "eza|exa" \
        "bat" \
        "ripgrep" \
        "fd-find|fd" \
        "tmux" \
        "neovim" \
        "zoxide" \
        "ca-certificates"
      ;;
    dnf)
      install_package_candidates "$manager" \
        "zsh" \
        "git" \
        "curl" \
        "wget" \
        "unzip" \
        "fzf" \
        "eza|exa" \
        "bat|batcat" \
        "ripgrep" \
        "fd-find|fd" \
        "tmux" \
        "neovim" \
        "zoxide" \
        "ca-certificates"
      ;;
    pacman)
      log "Refreshing pacman package index"
      require_sudo pacman -Sy --noconfirm
      install_package_candidates "$manager" \
        "zsh" \
        "git" \
        "curl" \
        "wget" \
        "unzip" \
        "fzf" \
        "eza|exa" \
        "bat" \
        "ripgrep" \
        "fd|fd-find" \
        "tmux" \
        "neovim" \
        "zoxide" \
        "ca-certificates"
      ;;
    *)
      warn "Unsupported package manager. Install the required packages manually."
      ;;
  esac
}

backup_if_needed() {
  local target="$1"
  local backup="$2"

  if [[ -e "$target" && ! -e "$backup" ]]; then
    cp -a "$target" "$backup"
    log "Backed up $target to $backup"
  fi
}

install_file() {
  local source_file="$1"
  local target_file="$2"

  mkdir -p "$(dirname "$target_file")"
  backup_if_needed "$target_file" "$target_file.pre-dotfiles-backup"
  cp "$source_file" "$target_file"
  normalize_file_line_endings "$target_file"
}

normalize_file_line_endings() {
  local target_file="$1"

  [[ -f "$target_file" ]] || return
  sed -i 's/\r$//' "$target_file"
}

sync_dir() {
  local source_dir="$1"
  local target_dir="$2"

  rm -rf "$target_dir"
  mkdir -p "$(dirname "$target_dir")"
  cp -R "$source_dir" "$target_dir"
  normalize_tree_line_endings "$target_dir"
}

normalize_tree_line_endings() {
  local target_dir="$1"

  [[ -d "$target_dir" ]] || return

  find "$target_dir" -type f \
    \( -name '*.zsh' -o -name '*.zsh-theme' -o -name '*.sh' -o -name '.version' -o -name '.revision-hash' \) \
    -exec sed -i 's/\r$//' {} +
}

install_oh_my_zsh() {
  if [[ -d "$OH_MY_ZSH_DIR" ]]; then
    log "Oh My Zsh already present at $OH_MY_ZSH_DIR"
    return
  fi

  log "Cloning Oh My Zsh"
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$OH_MY_ZSH_DIR"
}

install_custom_assets() {
  log "Syncing custom plugins and themes"
  sync_dir "$CUSTOM_DIR/plugins/zsh-autosuggestions" "$OH_MY_ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions"
  sync_dir "$CUSTOM_DIR/plugins/zsh-syntax-highlighting" "$OH_MY_ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting"
  sync_dir "$CUSTOM_DIR/themes/powerlevel10k" "$OH_MY_ZSH_CUSTOM_DIR/themes/powerlevel10k"
  sync_dir "$CUSTOM_DIR/themes/spaceship-prompt" "$OH_MY_ZSH_CUSTOM_DIR/themes/spaceship-prompt"
}

install_shell_files() {
  log "Installing zsh configuration"
  install_file "$ZSH_DIR/.zshrc" "$HOME/.zshrc"
  install_file "$ZSH_DIR/.zsh_aliases" "$HOME/.zsh_aliases"
  install_file "$ZSH_DIR/.p10k.zsh" "$HOME/.p10k.zsh"
}

set_default_shell() {
  local zsh_path

  if ! have zsh; then
    warn "zsh is not installed yet; skipping default shell change"
    return
  fi

  zsh_path="$(command -v zsh)"

  if [[ "${SHELL:-}" == "$zsh_path" ]]; then
    log "zsh is already the default shell"
    return
  fi

  if have chsh; then
    if chsh -s "$zsh_path" "$USER"; then
      log "Default shell changed to $zsh_path"
      return
    fi
  fi

  warn "Could not change the default shell automatically. Run: chsh -s $zsh_path"
}

print_font_note() {
  log "Select 'JetBrainsMono Nerd Font' in your terminal settings after installation."
}

main() {
  install_packages
  install_oh_my_zsh
  install_custom_assets
  install_shell_files
  set_default_shell
  print_font_note
  log "Installation complete. Start a new zsh session or run: exec zsh"
}

main "$@"
