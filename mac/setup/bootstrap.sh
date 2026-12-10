#!/usr/bin/env bash
# Fresh Mac (Homebrew already installed): packages, dotfiles, macOS settings. Safe to re-run.
set -euo pipefail
repo="$(cd "$(dirname "$0")/../.." && pwd)"

brew bundle --file="$repo/mac/setup/Brewfile"

# common/home + mac/home into ~ (creates ~/.config, ~/.local/bin, ~/.claude as real folders first)
"$repo/install" mac
"$repo/common/scripts/claude-tui.sh"

"$repo/mac/setup/macos.sh"
"$repo/mac/setup/wallpaper.sh"
