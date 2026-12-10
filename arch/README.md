# Arch

Arch with Hyprland, following the common keymap (`KEYMAP.md` at the repo root).

| Piece | Choice |
|---|---|
| Disk | btrfs with snapshots (snapper), encrypted with LUKS |
| Boot | Limine; every snapshot gets a boot entry with its own kernel (`limine-mkinitcpio-hook` + `limine-snapper-sync`) |
| Login | text login on tty1, then Hyprland starts by itself (`home/.zprofile`) |
| Desktop | Hyprland (Lua config), waybar, rofi, swaync, hyprlock, hyprpaper |
| Terminal | Alacritty + tmux, zsh |
| AUR | paru |

## Install

1. Boot the Arch ISO. Wi-Fi, if needed: `iwctl station wlan0 connect <network>`.
2. Get the archinstall answers and start it:

   ```sh
   curl -LO https://raw.githubusercontent.com/rubengpb/dotfiles/main/arch/setup/archinstall/config.json
   archinstall --config config.json
   ```

3. In the menu, fill in what the file leaves out on purpose (it depends on
   the machine, or it is a password):
   - **Disk configuration** → Partitioning → *Use a best-effort default
     partition layout* → the disk → **btrfs** → subvolumes: yes →
     compression: yes. Then **Disk encryption** → LUKS, a password, and the
     root partition. Then **Btrfs snapshots** → **Snapper**.
     Pick the disk in the menu, not in the file: archinstall 4.5 drops the
     Snapper choice when the disk layout comes from a JSON file.
   - **Authentication** → user `rgpb` with sudo (no root password needed).
   - Check the rest (Limine, Spanish keyboard, NetworkManager, pipewire,
     bluetooth...) and **Install**. Reboot when it ends.
4. Log in on the text console (the disk password comes first) and run:

   ```sh
   git clone https://github.com/rubengpb/dotfiles.git ~/dotfiles
   ~/dotfiles/arch/setup/bootstrap.sh
   ```

   It asks for the sudo password once and shows each AUR PKGBUILD before
   building it (press `q`, then confirm). It also moves the boot menu to
   `/boot/limine.conf` (written by limine-mkinitcpio-hook) and adds the
   `btrfs-overlayfs` hook so snapshots can boot.
5. Log out (`exit`) and back in on tty1: Hyprland starts. `Mod+Shift+'`
   opens the keymap.

## Day to day

| What | How |
|---|---|
| Update everything | `paru` (official repos and AUR; snap-pac takes a snapshot before and after) |
| Go back to before an update | reboot, Limine menu → Snapshots → pick one; once in, `limine-snapper-restore` makes it permanent |
| List snapshots | `sudo snapper list` |
| Re-run the setup | `arch/setup/bootstrap.sh` (or one step: `--list`) |
| Settings | `Mod+s` panel: Wi-Fi and Bluetooth toggles, volume and brightness sliders. `Mod+Shift+s`: menu with everything (networks, devices, sound, displays, theme). Fn keys show a pop-up (swayosd) |
| Hyprland config | `arch/home/.config/hypr/hyprland.lua`, reloads on save (`Mod+Shift+e`, `r` forces it) |

## Layout

```
arch/
├── home/                  stowed into ~ (with common/home) by ./install arch
│   ├── .zprofile          tty1 login → Hyprland
│   ├── .config/hypr/      hyprland.lua, hyprlock.conf, hyprpaper.conf
│   ├── .config/waybar/    top bar
│   ├── .config/rofi/      launcher, window search, menus
│   ├── .config/swaync/    notifications
│   ├── .config/zsh/os.zsh Arch bits of the shell
│   └── .local/bin/        rofi-settings (Mod+Shift+s)
└── setup/
    ├── archinstall/       answers for archinstall (no disk, no passwords)
    ├── bootstrap.sh       runs the steps: arch/setup/steps + common/setup/steps
    ├── steps/             packages, aur, services, desktop
    └── packages/          pacman.txt, aur.txt, npm.txt, repos.txt
```

The i3, wofi and waypaper folders in `home/.config` are older configs kept
for other machines; the Arch setup does not use them.

## On this ASUS (VivoBook, Iris Xe)

- Its NVMe sits behind Intel VMD: archinstall detects it on that hardware; in
  the BIOS, VMD can also be turned off (SATA mode: AHCI) if the disk is not seen.
- `vulkan-intel`, `intel-media-driver` and `sof-firmware` (sound) are in
  `packages/pacman.txt`.
- Turn Secure Boot off in the BIOS before booting the ISO.
