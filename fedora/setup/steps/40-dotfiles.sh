# link the dotfiles into $HOME: common/home + fedora/home (see install at the repo root)

if ! have stow; then warn "stow missing (run the dnf step first)"; exit 1; fi

# install refuses to link over real files and lists them: decide what to keep.
if ! run "$DOTFILES/install" fedora; then
  warn "move or delete those files, then re-run: fedora/setup/bootstrap.sh dotfiles"
  exit 1
fi
ok "dotfiles linked"
