# Fedora only. Sourced by ~/.zshrc (common/home/.zshrc), before zoxide.

# Completions installed system-wide as bash scripts
for f in /etc/bash_completion.d/{uv,uvx,rabbitmqadmin}; do
  [[ -r $f ]] && source "$f"
done
[[ -x /usr/local/bin/aws_completer ]] && complete -C /usr/local/bin/aws_completer aws

alias pof='poweroff'
alias bat=batcat
alias xsell='xsel --clipboard'

# asdf (only with setup/bootstrap.sh --extras)
[ -f "$HOME/.asdf/asdf.sh" ] && . "$HOME/.asdf/asdf.sh"
[ -f "$HOME/.asdf/completions/asdf.bash" ] && . "$HOME/.asdf/completions/asdf.bash"

# Go
export GOPATH=$HOME/go
export PATH="$PATH:/usr/local/go/bin:$GOPATH/bin"

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

export PATH="$PATH:$HOME/.spicetify"

# sdkman, ghcup, opam, rustup
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"
[ -f "$HOME/.ghcup/env" ] && . "$HOME/.ghcup/env"
[[ -r "$HOME/.opam/opam-init/init.zsh" ]] && source "$HOME/.opam/opam-init/init.zsh" >/dev/null 2>&1
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# railway (setup/ installs it without letting it edit ~/.zshrc)
[ -f "$HOME/.railway/env" ] && source "$HOME/.railway/env"
