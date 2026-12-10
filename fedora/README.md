# Fedora

Fedora + GNOME. `fedora/home/` holds what only Fedora links (GNOME extension,
fontconfig, `.config/zsh/os.zsh`); everything else comes from `common/home/`.
Paths below are relative to the repo root.

# 1. Setup structure

```
fedora/setup/
├── bootstrap.sh          entry point: runs the steps in order
├── check.sh              validates the lists and URLs, installs nothing
├── drift.sh              reports installed tools missing from the lists
├── lib.sh                helpers shared by the scripts
├── steps/                one file per step, run in numeric order
├── packages/             what to install: plain lists, one item per line
└── gnome/                GNOME settings (dconf dumps) + save.sh, KEYMAP.md (shortcuts)
```

Every step checks what is already there and only does what is missing, so any
step can be re-run safely.

| Step | File | What it does | Reads |
|---|---|---|---|
| `repos` | `10-repos.sh` | adds third-party dnf repos (Docker; Tailscale, LibreWolf, Sublime and VS Code are extras but their repos are always added) | |
| `dnf` | `20-dnf.sh` | installs dnf packages | `dnf.txt` (+ `dnf-extras.txt`, `manual-extras.txt`) |
| `services` | `25-services.sh` | enables docker (and tailscaled with `--extras`), adds you to the docker group | |
| `flatpak` | `30-flatpak.sh` | installs Flatpak apps from Flathub | `flatpak.txt` (+ `flatpak-extras.txt`) |
| `dotfiles` | `40-dotfiles.sh` | runs `./install fedora` (links `common/home` + `fedora/home`) | |
| `terminal` | `50-terminal.sh` | zsh as login shell, tmux plugins, Nerd Font and emoji font | |
| `user-tools` | `60-user-tools.sh` | Claude Code, opencode, herdr, Zen + Tridactyl (railway with `--extras`); runs `claude-tui.sh` and `zen-link.sh`; pip and npm packages | `pip.txt`, `npm.txt` |
| `languages` | `70-languages.sh` | ghcup (haskell); with `--extras`: asdf (erlang, elixir), opam (ocaml) | `asdf-extras.txt` |
| `gnome` | `80-gnome.sh` | installs and enables GNOME extensions, applies GNOME settings | `gnome-extensions.txt`, `gnome/*.dconf` |
| `home` | `90-home.sh` | creates `~/usrtmp ~/personal ~/work ~/studies`, clones personal repos | `repos.txt` |

Files in `packages/` (the "Reads" column):

- `*.txt`: installed on every machine.
- `*-extras.txt`: occasional tools, only installed with `--extras`: erlang/elixir
  (asdf), OCaml, LaTeX, tailscale, VS Code, extra browsers, railway…
- `manual-extras.txt`: `.rpm` files downloaded by hand; bootstrap only reminds you.
- `drift-ignore.txt`: dnf packages `drift.sh` should not report.

# 2. Load the config

On a new Fedora machine:

```sh
git clone https://github.com/rubengpb/dotfiles.git ~/dotfiles
cd ~/dotfiles
fedora/setup/bootstrap.sh --dry-run    # optional: see what it would do
fedora/setup/bootstrap.sh              # add --extras for the occasional tools
```

Without `--extras` you get the daily setup (shell, editors, docker, Claude
Code, Zen, haskell). `--extras` adds what a full clone of a machine needs:
erlang/elixir via asdf, OCaml, LaTeX, tailscale, VS Code, railway and the
occasional apps (see `fedora/setup/packages/*-extras.txt`).

Run it as your user, never with `sudo` (it refuses: everything would land in
`/root`). It asks for the sudo password once at the start and keeps it valid
until it ends, so you can leave it running. Only dnf, repos, services, flatpak
and the login shell change use sudo. If a step fails, the others still run and
the summary tells you which ones to re-run.

After the first run:

1. Log out and back in (zsh, docker group, GNOME extensions).
2. `gh auth login`, then `fedora/setup/bootstrap.sh home` to clone the personal repos.
3. `sudo tailscale up` (if installed with `--extras`).
4. Open Zen once, close it, then `fedora/setup/bootstrap.sh user-tools` (see `common/zen/README.md`).

# 3. Load the config step by step

Pass step names to run only those. They always run in numeric order, whatever
order you type them in.

```sh
fedora/setup/bootstrap.sh --list                 # steps and what they do
fedora/setup/bootstrap.sh dnf flatpak            # only these two steps
fedora/setup/bootstrap.sh --dry-run gnome        # preview one step
fedora/setup/bootstrap.sh --extras dnf flatpak   # steps + occasional tools
```

Common cases:

| I want to… | Run |
|---|---|
| link the dotfiles only | `./install fedora` (or `fedora/setup/bootstrap.sh dotfiles`) |
| install what I just added to a list | `fedora/setup/bootstrap.sh dnf` (or `flatpak`, `user-tools`…) |
| apply the saved GNOME settings | `fedora/setup/bootstrap.sh gnome` (backup of the old ones in `~/.local/state/dotfiles-setup/`) |
| relink the Zen config | `common/scripts/zen-link.sh` (`status` to check) |
| merge the Claude Code visual settings | `common/scripts/claude-tui.sh` |

Some steps need an earlier one to have run at least once:

| Step | Needs |
|---|---|
| `dotfiles` | `dnf` (stow) |
| `terminal` | `dnf` (zsh, tmux), `dotfiles` (`tmux.conf`, which TPM reads) |
| `user-tools` | `dnf` (npm, jq), `dotfiles` (`.npmrc`) |
| `gnome` | `dnf` (jq), `dotfiles` (notification-keys extension, in `fedora/home`) |
| `home` | `dnf` (gh) and `gh auth login` |

# Keeping it up to date

| I want to… | Do |
|---|---|
| add a tool | add a line to the right `fedora/setup/packages/*.txt`, then `fedora/setup/check.sh` |
| check the lists and URLs before committing | `fedora/setup/check.sh` (installs nothing) |
| check nothing is missing from the lists | `fedora/setup/drift.sh` |
| add a language to Neovim | a file in `common/home/.config/nvim/lua/langs/` (fields in its `init.lua`) and a case in `common/scripts/nvim-check.lua` |
| check every Neovim language works (LSP, highlighting, format) | `common/scripts/nvim-check.sh` (or `common/scripts/nvim-check.sh rust go`) |
| keep GNOME settings I changed | `fedora/setup/gnome/save.sh`, then review `git diff fedora/setup/gnome` |
