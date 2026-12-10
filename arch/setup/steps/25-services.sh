# system services and groups (docker, snapshots, ssd trim, lid)

# archinstall already enables NetworkManager, bluetooth and the audio server.
# limine-snapper-sync adds a boot entry for every snapper snapshot.
for unit in docker.service fstrim.timer snapper-cleanup.timer limine-snapper-sync.service; do
  if ! systemctl list-unit-files "$unit" >/dev/null 2>&1; then
    warn "$unit is not installed (run the packages and aur steps first)"
  elif systemctl is-enabled --quiet "$unit"; then
    ok "$unit enabled"
  else
    run sudo systemctl enable --now "$unit"
  fi
done

# Booting a snapshot from the Limine menu needs the btrfs-overlayfs hook (the
# snapshot is read-only; the overlay lets the system start on top of it).
# limine-update rebuilds the initramfs and the boot entries (limine-snapper-sync README).
if ! have limine-update; then
  warn "limine-update missing (run the aur step first)"
elif grep -qE '^HOOKS=.*\bbtrfs-overlayfs\b' /etc/mkinitcpio.conf; then
  ok "btrfs-overlayfs hook (snapshots boot)"
else
  run sudo sed -i -E '/^HOOKS=/ s/\bfilesystems\b/filesystems btrfs-overlayfs/' /etc/mkinitcpio.conf
  run sudo limine-update
fi

# docker: run it without sudo. video: swayosd writes the screen brightness
# (its udev rule gives the video group write access).
for group in docker video; do
  if id -nG "$USER" | tr ' ' '\n' | grep -qx "$group"; then
    ok "$USER in group $group"
  else
    run sudo usermod -aG "$group" "$USER"
    warn "log out and back in for group $group"
  fi
done

# Closing the lid never suspends, as on Fedora (logind's default is suspend
# unless an external monitor is attached). logind reloads in place.
lid_conf=/etc/systemd/logind.conf.d/lid.conf
lid_want=$'[Login]\nHandleLidSwitch=ignore\nHandleLidSwitchExternalPower=ignore\nHandleLidSwitchDocked=ignore'
if [[ "$(cat "$lid_conf" 2>/dev/null)" == "$lid_want" ]]; then
  ok "lid close does not suspend"
else
  run sudo mkdir -p "${lid_conf%/*}"
  run_sh "printf '%s\n' '$lid_want' | sudo tee '$lid_conf' >/dev/null"
  run sudo systemctl reload systemd-logind
fi
