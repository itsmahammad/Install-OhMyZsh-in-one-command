# Dotfiles

Portable zsh dotfiles built from the current Fedora WSL setup and made reproducible for Fedora, Arch/EndeavourOS, Ubuntu/Debian, and WSL.

## Included

- Zsh configuration with Oh My Zsh
- Powerlevel10k as the default theme
- Spaceship kept as an optional backup theme
- Vendored custom plugins:
  - `zsh-autosuggestions`
  - `zsh-syntax-highlighting`
- Vendored custom themes:
  - `powerlevel10k`
  - `spaceship-prompt`
- Preserved prompt config in `zsh/.p10k.zsh`
- One-command installer in `install.sh`

## Supported platforms

- Fedora and other `dnf`-based systems
- Arch Linux and EndeavourOS via `pacman`
- Ubuntu, Debian, and WSL via `apt`

## Installed tools

The installer attempts to install these tools when available from the detected package manager:

- `zsh`
- `git`
- `curl`
- `wget`
- `unzip`
- `fzf`
- `eza`
- `bat`
- `ripgrep`
- `fd`
- `tmux`
- `neovim`
- `zoxide`

Debian and Ubuntu compatibility is handled in the shell config for `batcat` and `fdfind`.

## Install

Clone the repo and run:

```bash
./install.sh
```

The installer will:

- install missing packages
- clone Oh My Zsh if needed
- sync the vendored themes and plugins into `~/.oh-my-zsh/custom`
- install `~/.zshrc`, `~/.zsh_aliases`, and `~/.p10k.zsh`
- try to make `zsh` the default shell when possible

## Font requirement

Select `JetBrainsMono Nerd Font` in your terminal after installation. Powerlevel10k needs a Nerd Font to render correctly.

## Switching to Spaceship later

Edit `~/.zshrc` and set:

```zsh
export DOTFILES_ZSH_THEME="spaceship-prompt/spaceship"
```

Then reload:

```zsh
source ~/.zshrc
```

## Layout

```text
dotfiles/
  install.sh
  README.md
  AGENTS.md
  zsh/
    .zshrc
    .zsh_aliases
    .p10k.zsh
  oh-my-zsh-custom/
    plugins/
    themes/
```
