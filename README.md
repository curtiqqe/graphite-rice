# graphite-rice

Personal **Graphite** desktop rice for a Hyprland setup (CachyOS/Arch).

This repo contains the visual/theming configuration ("оформление") for the desktop: Hyprland, Quickshell, Waybar, terminals, GTK, fonts, notifications, and related app styling.

## What's included

- **Hyprland** (`.config/hypr/`) — main compositor config (Lua), palette, wallpaper config, XDPH
- **Quickshell** (`.config/quickshell/`) — `graphite-dashboard` and `glass-dock`
- **Waybar** (`.config/waybar/`) — bar config, styling, scripts, icons
- **Terminals** — `kitty`, `alacritty` (with Graphite/Noctalia themes), `foot`
- **Shell / prompt** — `fish` config + functions
- **Launcher / UI** — `fuzzel`, `dunst`
- **GTK** — `gtk-2.0`, `gtk-3.0`, `gtk-4.0` (adw-gtk3-dark, Papirus-Dark icons)
- **Fonts / env** — `fontconfig`, `environment.d/10-rice.conf`
- **System visuals** — `fastfetch`, `btop` (themes), `cava`
- **KDE integration** — `kdeglobals`
- **Other** — `graphite-gaming` (MangoHud/gamemode presets)
- **Wallpaper & logos** — `.local/share/backgrounds/`, `.local/share/logos/`
- **Helper scripts** — `.local/bin/` (`toggle-graphite-dashboard`, `graphite-game-mode`)

## Theme details

- GTK theme: `adw-gtk3-dark`
- Icons: `Papirus-Dark`
- Cursor: `Bibata-Modern-Ice` (size 24)
- Font: `Inter 10.5`
- Palette / accent: Graphite (cyan accent)

## Quick install

```sh
git clone https://github.com/curtiqqe/graphite-rice.git
cd graphite-rice
./install.sh
```

The installer will:
- back up your existing configs to `~/.config/rice-backup-<timestamp>/`
- copy the rice configs into `~/.config/`
- install wallpapers/logos into `~/.local/share/`
- install helper scripts into `~/.local/bin/`

> Review the script before running it. It's a personal rice snapshot, so you may want to copy only selected parts.

## Manual install

Copy only what you need, for example:

```sh
cp -r .config/hypr ~/.config/
cp -r .config/quickshell ~/.config/
cp -r .config/waybar ~/.config/
mkdir -p ~/.local/share/backgrounds && cp .local/share/backgrounds/* ~/.local/share/backgrounds/
```

## Dependencies (Arch/CachyOS)

```sh
sudo pacman -S hyprland hyprpaper quickshell waybar dunst fuzzel \
  kitty alacritty foot fish fastfetch btop cava \
  ttf-inter papirus-icon-theme adw-gtk-theme
# AUR (cursor):
# yay -S bibata-cursor-theme-bin
```

## Notes

- Quickshell configs are included (`graphite-dashboard`, `glass-dock`).
- After install, log out and back into Hyprland (or reload the config).
- Adjust monitor/output-specific settings in Hyprland/Waybar for your hardware.
