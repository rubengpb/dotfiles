# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add in Powerlevel10k
zinit ice depth=1; zinit light romkatv/powerlevel10k

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Add in snippets
zinit snippet OMZP::git
zinit snippet OMZP::sudo

# Load completions
autoload bashcompinit && bashcompinit
autoload -Uz compinit && compinit

# Load edit command line plugin
autoload -z edit-command-line
zle -N edit-command-line

zinit cdreplay -q

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Keybindings
bindkey -v
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^y' autosuggest-accept
bindkey '^e' edit-command-line


# History
HISTSIZE=20000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# Aliases
alias :q='exit'
alias ls='ls --color'
alias lla='ls -lah'
alias c='clear'
alias aenv='source .venv/bin/activate'
alias cenv='python3 -m venv .venv'
alias denv='rm -r -I -v .venv'
alias n='nvim'
alias v='vim'
alias nvimx='NVIM_APPNAME=nvimexample nvim'
alias cl='claude'
alias j='just'

# Shell integrations
command -v fzf >/dev/null && source <(fzf --zsh)

# Paths
export PATH="$HOME/.local/bin:$PATH"
export PATH="$PATH:$HOME/.node/bin"

# Set neovim as the default editor
export EDITOR=nvim

# Avoid warning message
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

# What only one system needs (toolchains, completions, aliases) lives in
# <system>/home/.config/zsh/os.zsh of the dotfiles repo.
[ -f "$HOME/.config/zsh/os.zsh" ] && source "$HOME/.config/zsh/os.zsh"

# zoxide must be initialized last (its doctor warns otherwise)
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd zsh)"
