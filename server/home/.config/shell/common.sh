# Shared by the server .bashrc and .zshrc: environment and aliases, POSIX sh.
export EDITOR=vim
export PATH="$HOME/.local/bin:$PATH"

alias :q='exit'
alias ls='ls --color=auto'
alias lla='ls -lah'
alias c='clear'
alias v='vim'
alias n='vim'
alias t='tmux new -A -s main'
alias aenv='. .venv/bin/activate'
alias cenv='python3 -m venv .venv'
