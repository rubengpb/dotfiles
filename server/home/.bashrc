# Minimal bash for servers. Keeps the distro defaults, adds history, vi mode and aliases.
[ -f /etc/bashrc ] && . /etc/bashrc
[ -f /etc/bash.bashrc ] && . /etc/bash.bashrc
[[ $- == *i* ]] || return

[ -f "$HOME/.config/shell/common.sh" ] && . "$HOME/.config/shell/common.sh"

set -o vi
HISTSIZE=20000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize
bind '"\C-p": history-search-backward'
bind '"\C-n": history-search-forward'

# user@host:dir, host in orange (servers), $ in red when the last command failed
PS1='\[\e[38;5;208m\]\u@\h\[\e[0m\]:\[\e[34m\]\w\[\e[0m\] $( [ $? = 0 ] && printf "\[\e[32m\]" || printf "\[\e[31m\]" )\$\[\e[0m\] '
