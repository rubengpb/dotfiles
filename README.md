# dotfiles

My configuration for every system I use: Fedora, macOS, Arch, NixOS and
servers, in one repo. What is the same everywhere lives once in `common/`;
each system only adds what is its own.

# 1. Repo structure

Every `home/` folder mirrors `$HOME`: `common/home/.config/nvim/` ends up as
`~/.config/nvim/`. Only what is inside a `home/` gets linked; the rest
(`setup/`, `scripts/`, READMEs) stays in the repo.

```
dotfiles/
├── install               links common/home + <system>/home into ~ (section 2)
│
├── common/               the same on every system
│   ├── home/             nvim, tmux (+ TPM), alacritty, zsh, git, Claude Code,
│   │                     tridactyl, zathura, ruff, herdr, tmux-sessionizer
│   ├── scripts/          claude-tui.sh, zen-link.sh, nvim-check
│   ├── setup/            the setup runner and the steps every Linux shares
│   │                     (link dotfiles, terminal, per-user tools, home folders)
│   └── zen/              Zen Browser profile (linked by zen-link.sh, see zen/README.md)
│
├── fedora/               Fedora + GNOME (see fedora/README.md)
│   ├── home/             GNOME extension, fontconfig, zsh os.zsh
│   └── setup/            bootstrap.sh and its steps, package lists, GNOME settings
├── mac/                  macOS
│   ├── home/             AeroSpace, Karabiner, SketchyBar, borders, zsh os.zsh
│   ├── setup/            bootstrap.sh, Brewfile, macOS defaults, wallpaper
│   └── KEYMAP.md
├── arch/                 Arch + Hyprland (see arch/README.md)
│   ├── home/             hyprland.lua, waybar, rofi, swaync, hyprlock, zsh os.zsh
│   └── setup/            archinstall answers, bootstrap.sh and its steps, package lists
├── server/               minimal, for remote machines: no plugins, nothing downloaded
│   └── home/             .bashrc, .zshrc, .vimrc, .tmux.conf (prefix C-b)
│
└── wallpapers/           Fedora and macOS backgrounds
```

## Where does a file go?

| The file is… | Put it in |
|---|---|
| the same on every system | `common/home/` |
| only for one system | `<system>/home/` |
| mostly the same, with a few system-only lines | `common/home/`, and the lines in a file of `<system>/home/` that the common one loads |

The shell does the last one: `common/home/.zshrc` sources
`~/.config/zsh/os.zsh` when it exists, and each system keeps its own in
`<system>/home/.config/zsh/os.zsh` (Fedora: sdkman, nvm, go…; macOS: Java and
Android SDK).

Two packages must never ship the same file: `install` would stop with a conflict.

# 2. Link the dotfiles: `install`

```sh
./install              # detects the system: fedora, arch or mac
./install fedora       # or name it: fedora | arch | mac | server
./install fedora -n    # dry run: show what would change
./install fedora -u    # unlink everything it linked
```

Safe to re-run whenever the repo changes (`git pull && ./install`): it adds
links for new files and removes those of deleted ones. If a real file is
where a link should go, it changes nothing and lists the files to move.

It uses `stow` when installed; without it (a bare server) it links file by file.
NixOS does not use it: home-manager links `common/home` (coming in `nixos/`).

# 3. A new machine

| System | Run |
|---|---|
| Fedora | `git clone https://github.com/rubengpb/dotfiles.git ~/dotfiles && ~/dotfiles/fedora/setup/bootstrap.sh` (details: `fedora/README.md`) |
| Arch | archinstall with `arch/setup/archinstall/config.json`, then `git clone https://github.com/rubengpb/dotfiles.git ~/dotfiles && ~/dotfiles/arch/setup/bootstrap.sh` (details: `arch/README.md`) |
| macOS | install Homebrew, then `git clone https://github.com/rubengpb/dotfiles.git ~/dotfiles && ~/dotfiles/mac/setup/bootstrap.sh` |
| server | `git clone --depth 1 https://github.com/rubengpb/dotfiles.git ~/dotfiles && ~/dotfiles/install server` |

The repo must live in `~/dotfiles`: the wallpapers, the keymap cheat sheet
and `tmux-sessionizer` point there.

# References

Neovim config started from `https://github.com/nvim-lua/kickstart.nvim`
