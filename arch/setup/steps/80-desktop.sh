# Hyprland desktop: user folders, default apps, dark mode, keyring at login

if ! have Hyprland; then warn "Hyprland is not installed (run the packages step first)"; exit 1; fi

# Documents, Downloads, Pictures... (in English, whatever the locale).
if [[ -f "$HOME/.config/user-dirs.dirs" ]]; then
  ok "user folders"
else
  run env LC_ALL=C xdg-user-dirs-update
fi
run mkdir -p "$HOME/Pictures/Screenshots"

# Default apps: Firefox for the web, zathura for PDFs.
want_default() {  # want_default <desktop file> <mime type>...
  local app="$1" mime
  shift
  for mime in "$@"; do
    if [[ "$(xdg-mime query default "$mime" 2>/dev/null)" == "$app" ]]; then continue; fi
    run xdg-mime default "$app" "$mime"
  done
  ok "$app opens: $*"
}
want_default firefox.desktop x-scheme-handler/http x-scheme-handler/https text/html
want_default org.pwmt.zathura.desktop application/pdf

# Dark mode for GTK and portal-aware apps (what GNOME's dark style sets).
if [[ "$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null)" == "'prefer-dark'" ]]; then
  ok "dark mode"
else
  run gsettings set org.gnome.desktop.interface color-scheme prefer-dark
  run gsettings set org.gnome.desktop.interface gtk-theme Adwaita-dark
fi

# Unlock the keyring with the login password (Arch wiki: GNOME/Keyring, "PAM
# step"), so browsers and git do not ask for it again. Both lines are
# "optional": if the module failed, login would still work.
pam=/etc/pam.d/login
if grep -q pam_gnome_keyring "$pam"; then
  ok "keyring unlocks at login"
else
  run_sh "sudo sed -i '/^auth.*include.*system-local-login/a auth       optional     pam_gnome_keyring.so' '$pam'"
  run_sh "echo 'session    optional     pam_gnome_keyring.so auto_start' | sudo tee -a '$pam' >/dev/null"
  ok "keyring unlocks at login (from the next login)"
fi
