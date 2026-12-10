# Arch only. Sourced by ~/.zshrc (common/home/.zshrc), before zoxide.

alias pof='poweroff'
alias xsell='wl-copy'

# Go
export GOPATH=$HOME/go
export PATH="$PATH:$GOPATH/bin"

# ghcup, rustup (when installed)
[ -f "$HOME/.ghcup/env" ] && . "$HOME/.ghcup/env"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# railway (setup/ installs it without letting it edit ~/.zshrc)
[ -f "$HOME/.railway/env" ] && source "$HOME/.railway/env"
