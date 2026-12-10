# Arch: after logging in on the first console (tty1), start Hyprland.
# The other consoles (Ctrl+Alt+F2...) stay plain shells for rescue work.
# Leaving Hyprland (Mod+Shift+e, e) ends this login too: the next prompt is
# the login prompt again.
# Hyprland inherits this environment: give it ~/.local/bin (rofi-settings,
# zen, claude...) now, since .zshrc, which adds it for shells, runs later.
[[ ":$PATH:" == *":$HOME/.local/bin:"* ]] || export PATH="$HOME/.local/bin:$PATH"

if [[ -z "$WAYLAND_DISPLAY" && "$XDG_VTNR" == 1 ]] && command -v start-hyprland >/dev/null; then
  exec start-hyprland
fi
