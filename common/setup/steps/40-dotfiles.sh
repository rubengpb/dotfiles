# link the dotfiles into $HOME: common/home + <system>/home (see install at the repo root)

if ! have stow; then warn "stow missing (run the packages step first)"; exit 1; fi

# install refuses to link over real files and lists them: decide what to keep.
if ! run "$DOTFILES/install" "$SYSTEM"; then
  warn "move or delete those files, then re-run: $SYSTEM/setup/bootstrap.sh dotfiles"
  exit 1
fi
ok "dotfiles linked"
