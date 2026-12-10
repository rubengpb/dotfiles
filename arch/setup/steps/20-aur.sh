# AUR packages with paru (packages/aur.txt); builds paru itself the first time

if have paru; then
  ok "paru"
else
  log "building paru (paru-bin from the AUR)"
  tmp="$(mktemp -d)"
  run git clone -q https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
  run_sh "cd '$tmp/paru-bin' && makepkg -si --noconfirm"
  rm -rf "$tmp"
fi

mapfile -t missing < <(pacman_missing aur)
if ((${#missing[@]} == 0)); then
  ok "all AUR packages installed"
elif [[ -t 0 ]]; then
  # In a terminal paru shows each PKGBUILD before building it: read it, the
  # AUR is not vetted like the official repos.
  log "AUR: ${missing[*]} (paru shows each PKGBUILD: q closes it, then confirm)"
  run paru -S --needed "${missing[@]}"
else
  # Unattended (no terminal, e.g. a test VM over ssh): no review.
  run paru -S --needed --noconfirm --skipreview "${missing[@]}"
fi
