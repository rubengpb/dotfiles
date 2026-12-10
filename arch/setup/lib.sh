# Arch setup: the shared helpers (common/setup/lib.sh) plus what only Arch
# needs. Sourced by bootstrap.sh and every step. Sourced, never run.

SYSTEM=arch
source "$(dirname "${BASH_SOURCE[0]}")/../../common/setup/lib.sh"

# The entries of list $1 that are not installed yet. pacman -T understands
# package names, virtual names (provides) and versions; it prints the missing ones.
pacman_missing() {
  local wanted
  mapfile -t wanted < <(packages "$1")
  ((${#wanted[@]})) || return 0
  pacman -T "${wanted[@]}" || true
}
