#!/usr/bin/env bash
# Sets up this Fedora machine from the dotfiles. Safe to re-run: every step
# checks what is already there and only does what is missing.
# Options and steps: fedora/setup/bootstrap.sh --help / --list
# (the runner is common/setup/run.sh, shared with the other systems).

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
source "$DOTFILES/common/setup/run.sh"
