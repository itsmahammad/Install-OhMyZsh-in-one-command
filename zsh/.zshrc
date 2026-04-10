# Powerlevel10k instant prompt. Keep near top.
if [[ -n "${USER:-}" ]] && [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh"
fi

export ZDOTDIR="${ZDOTDIR:-$HOME}"
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
export ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#663399,standout"
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE="20"
ZSH_AUTOSUGGEST_USE_ASYNC=1

# Optional spaceship settings kept only as backup theme settings.
SPACESHIP_PROMPT_ASYNC=true
SPACESHIP_PROMPT_ADD_NEWLINE=true
SPACESHIP_CHAR_SYMBOL=">"
SPACESHIP_PROMPT_ORDER=(
  time
  user
  dir
  git
  line_sep
  char
)

if command -v nvim >/dev/null 2>&1; then
  export EDITOR="nvim"
  export VISUAL="nvim"
elif command -v vim >/dev/null 2>&1; then
  export EDITOR="vim"
  export VISUAL="vim"
else
  export EDITOR="vi"
  export VISUAL="vi"
fi

# Debian/Ubuntu compatibility.
if command -v batcat >/dev/null 2>&1 && ! command -v bat >/dev/null 2>&1; then
  alias bat='batcat'
fi

if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
  alias fd='fdfind'
fi

# Better defaults.
alias la='ls -A'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias ..='cd ..'
alias ...='cd ../..'
alias reloadzsh='source ~/.zshrc'
alias zshconfig='${EDITOR:-vi} ~/.zshrc'
alias p10kconfig='${EDITOR:-vi} ~/.p10k.zsh'

if command -v tmux >/dev/null 2>&1; then
  alias tm='tmux'
fi

if command -v eza >/dev/null 2>&1; then
  alias ls='eza'
  alias ll='eza -lah --icons'
  alias tree='eza --tree'
else
  alias ll='ls -lah'
fi

if command -v bat >/dev/null 2>&1; then
  alias cat='bat --paging=never'
fi

if command -v rg >/dev/null 2>&1; then
  alias grep='rg'
  alias rgf='rg --files'
fi

# Some distros ship broken symlinks in vendor completions (for example _docker).
# Drop that directory before Oh My Zsh runs compinit to avoid startup errors.
fpath=(${fpath:#/usr/share/zsh/vendor-completions})

source "$ZSH/oh-my-zsh.sh"

# fzf integration if available.
if command -v fzf >/dev/null 2>&1; then
  for fzf_bindings in \
    /usr/share/fzf/key-bindings.zsh \
    /usr/share/fzf/shell/key-bindings.zsh \
    /usr/share/doc/fzf/examples/key-bindings.zsh; do
    if [[ -f "$fzf_bindings" ]]; then
      source "$fzf_bindings"
      break
    fi
  done

  for fzf_completion in \
    /usr/share/fzf/completion.zsh \
    /usr/share/fzf/shell/completion.zsh \
    /usr/share/doc/fzf/examples/completion.zsh; do
    if [[ -f "$fzf_completion" ]]; then
      source "$fzf_completion"
      break
    fi
  done
fi

# zoxide integration if available.
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

if [[ -n "${WSL_DISTRO_NAME:-}" ]] && command -v wslview >/dev/null 2>&1; then
  export BROWSER="${BROWSER:-wslview}"
fi

if [[ -f "$HOME/.zsh_aliases" ]]; then
  source "$HOME/.zsh_aliases"
fi

[[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"
