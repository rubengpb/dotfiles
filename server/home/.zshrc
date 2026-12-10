# Minimal zsh for servers: no plugin manager, nothing downloaded.
[ -f "$HOME/.config/shell/common.sh" ] && . "$HOME/.config/shell/common.sh"

HISTSIZE=20000
SAVEHIST=$HISTSIZE
HISTFILE=~/.zsh_history
setopt appendhistory sharehistory hist_ignore_space hist_ignore_all_dups hist_find_no_dups

autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select

# vi mode, same extra keys as the desktop
bindkey -v
export KEYTIMEOUT=1
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
autoload -z edit-command-line && zle -N edit-command-line
bindkey '^e' edit-command-line

# user@host:dir, host in orange (servers), % in red when the last command failed
PROMPT='%F{208}%n@%m%f:%F{blue}%~%f %(?.%F{green}.%F{red})%#%f '
