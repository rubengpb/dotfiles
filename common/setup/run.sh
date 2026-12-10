# The step runner behind every <system>/setup/bootstrap.sh, which sources its
# own lib.sh (SYSTEM, SETUP...) and then this file. Sourced, never run.
#
#   <system>/setup/bootstrap.sh [options] [step...]
#
#   (no step)    run every step in order
#   step...      run only those steps, e.g. "packages dotfiles" (see --list)
#   --extras     also install the occasional tools (packages/*-extras.txt)
#   --dry-run    print what would be done, change nothing
#   --list       list the steps
#
# Steps are the files NN-name.sh in common/setup/steps (the same on every
# system) and in <system>/setup/steps, run together in NN order.

set -uo pipefail

step_name() { basename "$1" .sh | sed 's/^[0-9]*-//'; }

# Every step file, both folders, in NN order.
mapfile -t step_files < <(
  for f in "$DOTFILES"/common/setup/steps/[0-9]*.sh "$SETUP"/steps/[0-9]*.sh; do
    [[ -f "$f" ]] && printf '%s\t%s\n' "$(basename "$f")" "$f"
  done | sort | cut -f2
)

usage() {
  sed -n '4,14p' "$DOTFILES/common/setup/run.sh" | sed -e 's/^# \{0,1\}//' -e "s|<system>|$SYSTEM|"
}

# Where a step lives, for --list.
step_origin() { [[ "$1" == "$DOTFILES"/common/* ]] && echo common || echo "$SYSTEM"; }

wanted=()
for arg in "$@"; do
  case "$arg" in
    --extras) export EXTRAS=1 ;;
    --dry-run) export DRY_RUN=1 ;;
    --list)
      for f in "${step_files[@]}"; do
        printf '  %-12s %-7s %s\n' "$(step_name "$f")" "$(step_origin "$f")" "$(sed -n '1s/^# //p' "$f")"
      done
      exit 0 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $arg" >&2; usage; exit 2 ;;
    *) wanted+=("$arg") ;;
  esac
done

for w in "${wanted[@]}"; do
  found=0
  for f in "${step_files[@]}"; do [[ "$(step_name "$f")" == "$w" ]] && found=1; done
  ((found)) || { echo "unknown step: $w (see --list)" >&2; exit 2; }
done

selected() { ((${#wanted[@]} == 0)) || [[ " ${wanted[*]} " == *" $(step_name "$1") "* ]]; }

# Run as root, stow, fonts and every per-user tool would land in /root.
if [[ "$EUID" -eq 0 ]]; then
  echo "run $SYSTEM/setup/bootstrap.sh as your user, not with sudo: it asks for sudo itself, only where needed" >&2
  exit 1
fi

# Ask for sudo only when a step that will run uses it.
needs_sudo=0
for f in "${step_files[@]}"; do
  if selected "$f" && grep -qw sudo "$f"; then needs_sudo=1; break; fi
done

if [[ "$DRY_RUN" != 1 && "$needs_sudo" == 1 ]]; then
  log "sudo password (asked once, kept valid until bootstrap ends)"
  sudo -v || exit 1
  # sudo forgets the password 5 minutes after its last use: refresh it every
  # minute while this script lives, so long steps never ask again.
  ( while kill -0 "$$" 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 60; done ) &
  sudo_keepalive=$!
  trap 'kill "$sudo_keepalive" 2>/dev/null' EXIT
fi

failed=()
for f in "${step_files[@]}"; do
  selected "$f" || continue
  name="$(step_name "$f")"
  log "$name — $(sed -n '1s/^# //p' "$f")"
  # Each step runs in its own bash process: a failure stops that step, not the
  # rest. Not a ( subshell ) under ||: bash ignores set -e inside those.
  bash -c 'set -euo pipefail; source "$0"; source "$1"' "$SETUP/lib.sh" "$f" || failed+=("$name")
done

echo
if ((${#failed[@]})); then
  rerun="$SYSTEM/setup/bootstrap.sh"
  if [[ "$EXTRAS" == 1 ]]; then rerun+=" --extras"; fi
  warn "failed steps: ${failed[*]} (re-run with: $rerun ${failed[*]})"
  exit 1
fi
if [[ "$DRY_RUN" == 1 ]]; then log "done (dry run: nothing changed)"; else log "done"; fi
