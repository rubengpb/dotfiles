# GNOME: extensions and settings (fedora/setup/gnome/*.dconf)

if ! have gnome-shell; then warn "not a GNOME session, skipping"; exit 0; fi

shell_version="$(gnome-shell --version | grep -oE '[0-9]+' | head -1)"
ext_dir="$HOME/.local/share/gnome-shell/extensions"

# Lines of packages/gnome-extensions.txt: "<uuid>" (from extensions.gnome.org,
# or this repo when the folder exists) or "<uuid> git <url> [branch]" (built
# from source, for extensions whose release lags behind GNOME).
src_dir="$HOME/.local/src"

# Download URL of the newest release that supports this GNOME, empty if none.
# extensions.gnome.org answers with its latest release even when that one does
# not support the asked version, so check its shell_version_map.
ego_url() {
  curl -fsSL "https://extensions.gnome.org/extension-info/?uuid=$1&shell_version=$shell_version" 2>/dev/null |
    python3 -I -c '
import json, sys
try:
    d = json.loads(sys.stdin.read(), strict=False)
except ValueError:
    sys.exit()
if sys.argv[1] in d.get("shell_version_map", {}):
    print(d.get("download_url", ""))' "$shell_version"
}

supports() {  # supports <metadata.json>: lists this GNOME version
  python3 -I -c 'import json, sys; sys.exit(sys.argv[2] not in json.load(open(sys.argv[1])).get("shell-version", []))' "$1" "$shell_version" 2>/dev/null
}

from_git() {  # from_git <uuid> <url> <ref>: a branch, or any ref such as pull/123/head
  local uuid="$1" url="$2" ref="$3" src="$src_dir/$1" dest="$ext_dir/$1" head
  if [[ ! -d "$src/.git" ]]; then
    run git clone -q "$url" "$src" || { warn "$uuid: clone failed"; return; }
  fi
  run git -C "$src" fetch -q origin "$ref" && run git -C "$src" checkout -q -B dotfiles-build FETCH_HEAD ||
    { warn "$uuid: git update failed ($ref)"; return; }
  head="$(git -C "$src" rev-parse --short HEAD 2>/dev/null)"
  if [[ -f "$dest/.built-from" && "$(cat "$dest/.built-from")" == "$head" ]]; then
    ok "$uuid (git $head)"
    return
  fi
  # make install copies over the old files without removing them: start clean.
  # stdin from /dev/null: the build may run git commands that read stdin when it is not a terminal.
  if run make -s -C "$src" build </dev/null >/dev/null 2>&1 && run rm -rf "$dest" && run mkdir -p "$dest" &&
     run cp -r "$src/temp/." "$dest/" && run_sh "echo '$head' > '$dest/.built-from'"; then
    ok "$uuid built from git ($head)"
    warn "$uuid starts after logging out and back in"
  else
    warn "$uuid: build failed (see: make -C $src build)"
  fi
}

mapfile -t entries < <(read_list gnome-extensions)
uuids=()
for entry in "${entries[@]}"; do
  read -r uuid source url branch <<<"$entry"
  uuids+=("$uuid")
  if [[ "$source" == git ]]; then
    from_git "$uuid" "$url" "${branch:-main}"
    continue
  fi
  if [[ -d "/usr/share/gnome-shell/extensions/$uuid" ]]; then
    ok "$uuid"
    continue
  fi
  if [[ -d "$ext_dir/$uuid" ]] && supports "$ext_dir/$uuid/metadata.json"; then
    ok "$uuid"
    continue
  fi
  url="$(ego_url "$uuid")"
  if [[ -z "$url" ]]; then
    if [[ -d "$ext_dir/$uuid" ]]; then
      warn "$uuid: installed, but GNOME $shell_version is not in its metadata and no release supports it yet"
    else
      warn "$uuid: no release on extensions.gnome.org supports GNOME $shell_version"
    fi
    continue
  fi
  # rc: the exit code of the install, not of the rm that cleans up after it.
  if run_sh "zip=\"\$(mktemp --suffix=.zip)\" && curl -fsSL -o \"\$zip\" 'https://extensions.gnome.org$url' && gnome-extensions install --force \"\$zip\"; rc=\$?; rm -f \"\$zip\"; exit \$rc"; then
    ok "$uuid installed"
    warn "$uuid starts after logging out and back in"
  else
    warn "$uuid: download or install failed"
  fi
done

# `gnome-extensions enable` fails for an extension the running shell has not
# loaded yet (Wayland: until the next login), so edit the list directly. The
# list is set to exactly packages/gnome-extensions.txt: Fedora enables
# background-logo by default, and a GNOME Classic login leaves its four
# extensions (apps-menu, places-menu, window-list...) enabled in the session.
current="$(gsettings get org.gnome.shell enabled-extensions)"
new="$(python3 -I - "$current" "${uuids[@]}" <<'PY'
import ast, sys
current = ast.literal_eval(sys.argv[1].removeprefix("@as "))
wanted = sys.argv[2:]
print(str(wanted) if sorted(current) != sorted(wanted) else "")
PY
)"
if [[ -n "$new" ]]; then
  run gsettings set org.gnome.shell enabled-extensions "$new"
  warn "new extensions start after logging out and back in"
else
  ok "extensions enabled"
fi
if [[ "$(gsettings get org.gnome.shell disable-user-extensions)" == true ]]; then
  run gsettings set org.gnome.shell disable-user-extensions false
fi

# Settings. dconf load merges into the current values, so keep a full backup
# of what was there before.
backed_up=""
for entry in "${GNOME_DUMPS[@]}"; do
  read -r path name <<<"$entry"
  file="$SETUP/gnome/$name.dconf"
  if [[ ! -f "$file" ]]; then
    warn "$path is not saved yet: run fedora/setup/gnome/save.sh on the machine whose settings you want"
    continue
  fi
  if [[ "$(dconf dump "$path")" == "$(cat "$file")" ]]; then
    ok "$path"
    continue
  fi
  if [[ -z "$backed_up" ]]; then
    backed_up="$STATE/dconf-before-$(date +%Y%m%d-%H%M%S).ini"
    run mkdir -p "$STATE"
    run_sh "dconf dump / > '$backed_up'"
    [[ "$DRY_RUN" == 1 ]] || ok "previous settings saved in $backed_up (restore: dconf load / < that file)"
  fi
  run_sh "dconf load '$path' < '$file'"
  [[ "$DRY_RUN" == 1 ]] || ok "$path applied"
done

# Forge reads its look (border width and corners) from a CSS file in ~/.config,
# not from dconf: keep ours there and ask Forge to reload it.
forge_css="$HOME/.config/forge/stylesheet/forge/stylesheet.css"
if [[ -d "$ext_dir/forge@jmmaranan.com" ]]; then
  if cmp -s "$SETUP/gnome/forge.css" "$forge_css"; then
    ok "Forge stylesheet"
  else
    run mkdir -p "$(dirname "$forge_css")"
    run cp "$SETUP/gnome/forge.css" "$forge_css"
    run gsettings --schemadir "$ext_dir/forge@jmmaranan.com/schemas" set org.gnome.shell.extensions.forge css-updated "$(date +%s)"
    ok "Forge stylesheet applied"
  fi
fi

