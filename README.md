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
- **Wallpaper** — `.local/share/backgrounds/cyberpunk-graphite.jpg`

## Theme details

- GTK theme: `adw-gtk3-dark`
- Icons: `Papirus-Dark`
- Cursor: `Bibata-Modern-Ice` (size 24)
- Font: `Inter 10.5`
- Palette / accent: Graphite (cyan accent)

## Install (manual)

> This is a personal config snapshot. Review files before copying — some paths/options are machine-specific.

1. Clone the repo:
   ```sh
   git clone https://github.com/<your-username>/graphite-rice.git
   cd graphite-rice
   ```
2. Back up your current config, then copy what you need:
   ```sh
   cp -r .config/hypr ~/.config/
   cp -r .config/quickshell ~/.config/
   cp -r .config/waybar ~/.config/
   # ...and any other pieces you want
   ```
3. Copy the wallpaper:
   ```sh
   mkdir -p ~/.local/share/backgrounds
   cp .local/share/backgrounds/* ~/.local/share/backgrounds/
   ```
4. Install dependencies used by this rice (names may vary by distro), for example:
   - `hyprland`, `hyprpaper`, `quickshell`, `waybar`, `dunst`, `fuzzel`
   - `kitty` / `alacritty` / `foot`, `fish`, `fastfetch`, `btop`, `cava`
   - `adw-gtk3`, `papirus-icon-theme`, `bibata-cursor-theme`, `inter-font`

## Notes

- Quickshell configs are included (`graphite-dashboard`, `glass-dock`).
- The wallpaper is referenced by `hypr/hyprpaper.conf` as `~/.local/share/backgrounds/cyberpunk-graphite.jpg`.
- Adjust monitor/output-specific settings in Hyprland/Waybar to match your hardware.
