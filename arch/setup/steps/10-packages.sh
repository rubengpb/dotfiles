# pacman packages (packages/pacman.txt), with a full system upgrade

mapfile -t missing < <(pacman_missing pacman)
if ((${#missing[@]})); then
  log "installing ${#missing[@]}: ${missing[*]}"
  # -Syu: Arch does not support installing on top of an outdated system.
  run sudo pacman -Syu --needed --noconfirm "${missing[@]}"
else
  ok "all packages installed"
fi
