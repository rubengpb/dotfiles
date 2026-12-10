#!/usr/bin/env bash
# Toro wallpaper: light/dark version follows the system appearance. Safe to re-run.
set -euo pipefail
repo="$(cd "$(dirname "$0")/../.." && pwd)"

out="$HOME/Pictures/toro.heic"
swift "$repo/mac/setup/dynamic-wallpaper.swift" "$repo/wallpapers/toro-light.png" "$repo/wallpapers/toro-dark.png" "$out"
osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$out\""
