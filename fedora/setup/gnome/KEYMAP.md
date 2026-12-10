# GNOME keymap

The shortcuts are the same on every system: see [`KEYMAP.md`](../../../KEYMAP.md)
at the repo root (generated from `keymap/keymap.json`; `keymap/keymap.html`
to practise them). This file only says where GNOME keeps them.

## Where they live

| Shortcuts | File in `fedora/setup/gnome/` |
|---|---|
| windows, workspaces, switchers, keyboard layout, fullscreen, resize | `desktop.dconf` (`[wm/keybindings]`) |
| displays (`Super+Shift+d`) | `mutter.dconf` (`[keybindings]`) |
| screenshot, notifications, dash keys (cleared) | `shell-keybindings.dconf` |
| launchers (`custom-keybindings`), Settings, home folder | `settings-daemon.dconf` |
| tiling (Forge), launcher and window search (Switcher), last workspace (space-bar), clipboard, top bar | `extensions.dconf` |
| session mode (`Super+Shift+e`) | own extension `fedora/home/.local/share/gnome-shell/extensions/session-mode@rgpb` |
| notification keys (`Super+n`, `Shift+Delete` in the tray) | own extension `notification-keys@rgpb` |

Change them live with `gsettings` (or Extension Manager), then run
`fedora/setup/gnome/save.sh` and update `keymap/keymap.json` to match. GNOME
grabs a key when its binding is set: if another binding still holds that key,
the grab fails and is never retried. Free the key first, or set the binding
again once it is free.

## Kept as GNOME ships them

Outside the `Super` layer, so apps cannot use these keys:

| Keys | Action |
|---|---|
| `Alt+Tab` `Alt+<` `Alt+º` | switch window / app / window of the same app |
| `Alt+F2` | run a command |
| `Alt+F7` `Alt+F8` | move / resize the window with the keyboard |
| `Alt+F10` | maximize / restore |
| `Alt+space` | window menu |
| `Print` `Shift+Print` `Alt+Print` | screenshot UI / whole screen / window |
| `Ctrl+Shift+Esc` | system monitor |
| `Ctrl+Alt+Del` | log out |
| `Ctrl+Alt+F1…F12` | text console (back to the desktop: the one the session runs on, usually `F2`) |
