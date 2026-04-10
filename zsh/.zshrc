# Enable Powerlevel10k instant prompt. Keep this close to the top.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZDOTDIR="${ZDOTDIR:-$HOME}"
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
export ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"

# Default theme matches the current setup. To switch later:
# export DOTFILES_ZSH_THEME="spaceship-prompt/spaceship"
export DOTFILES_ZSH_THEME="${DOTFILES_ZSH_THEME:-powerlevel10k/powerlevel10k}"
ZSH_THEME="$DOTFILES_ZSH_THEME"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY
setopt SHARE_HISTORY
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS

zstyle ':omz:update' mode reminder

# Current autosuggestion behavior preserved from the existing machine.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#663399,standout"
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_USE_ASYNC=1

# Backup Spaceship settings stay available even while Powerlevel10k is active.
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

source "$ZSH/oh-my-zsh.sh"

if command -v nvim >/dev/null 2>&1; then
  export EDITOR="nvim"
  export VISUAL="nvim"
elif command -v vim >/dev/null 2>&1; then
  export EDITOR="vim"
  export VISUAL="vim"
fi

if command -v batcat >/dev/null 2>&1 && ! command -v bat >/dev/null 2>&1; then
  alias bat='batcat'
fi

if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
  alias fd='fdfind'
fi

if command -v eza >/dev/null 2>&1; then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -lah --group-directories-first --icons=auto'
  alias la='eza -a --group-directories-first --icons=auto'
  alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
fi

alias reloadzsh='source ~/.zshrc'
alias zshconfig='${EDITOR:-vi} ~/.zshrc'
alias p10kconfig='${EDITOR:-vi} ~/.p10k.zsh'
alias tm='tmux'
alias v='${EDITOR:-vi}'
alias grep='grep --color=auto'
alias rgf='rg --files'

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

for fzf_completion in \
  /usr/share/fzf/shell/completion.zsh \
  /usr/share/doc/fzf/examples/completion.zsh; do
  if [[ -f "$fzf_completion" ]]; then
    source "$fzf_completion"
    break
  fi
done

for fzf_bindings in \
  /usr/share/fzf/shell/key-bindings.zsh \
  /usr/share/doc/fzf/examples/key-bindings.zsh; do
  if [[ -f "$fzf_bindings" ]]; then
    source "$fzf_bindings"
    break
  fi
done

if [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
  export BROWSER="${BROWSER:-wslview}"
fi

if [[ -f "$HOME/.zsh_aliases" ]]; then
  source "$HOME/.zsh_aliases"
fi

if [[ -f "$HOME/.p10k.zsh" ]]; then
  source "$HOME/.p10k.zsh"
fi
