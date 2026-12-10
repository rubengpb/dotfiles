# Fedora setup: the shared helpers (common/setup/lib.sh) plus what only Fedora
# needs. Sourced by bootstrap.sh, check.sh, drift.sh, gnome/save.sh and every
# step. Sourced, never run.

SYSTEM=fedora
source "$(dirname "${BASH_SOURCE[0]}")/../../common/setup/lib.sh"

# GNOME settings kept in setup/gnome/<file>.dconf: "dconf-path file". save.sh
# writes them, the gnome step applies them, drift.sh compares them.
GNOME_DUMPS=(
  "/org/gnome/desktop/ desktop"
  "/org/gnome/mutter/ mutter"                     # fixed number of workspaces
  "/org/gnome/shell/app-switcher/ app-switcher"   # Alt+Tab: current workspace only
  "/org/gnome/shell/keybindings/ shell-keybindings"  # Super+c screenshot, Super+a free
  "/org/gnome/shell/extensions/ extensions"
  "/org/gnome/settings-daemon/plugins/ settings-daemon"
  "/org/gnome/system/ system"                     # location services
)
