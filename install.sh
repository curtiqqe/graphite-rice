#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.config/rice-backup-$TS"

log() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==>\033[0m %s\n' "$*"; }

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$BACKUP"
    local rel="${target#$HOME/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$target" "$BACKUP/$rel"
    warn "Backed up: $target -> $BACKUP/$rel"
  fi
}

copy_dir_contents() {
  local src="$1" dst="$2"
  mkdir -p "$dst"
  cp -a "$src/." "$dst/"
}

log "Graphite Rice installer"
log "Source: $ROOT"
echo

# Configs
CONFIG_DIRS=(
  hypr quickshell waybar dunst kitty alacritty foot fuzzel
  gtk-2.0 gtk-3.0 gtk-4.0 fontconfig fastfetch cava btop
  environment.d fish graphite-gaming
)

log "Installing config folders into ~/.config ..."
for name in "${CONFIG_DIRS[@]}"; do
  if [ -d "$ROOT/.config/$name" ]; then
    backup_if_exists "$HOME/.config/$name"
    mkdir -p "$HOME/.config"
    cp -a "$ROOT/.config/$name" "$HOME/.config/$name"
    log "Installed config: $name"
  fi
done

# Single config files
if [ -f "$ROOT/.config/kdeglobals" ]; then
  backup_if_exists "$HOME/.config/kdeglobals"
  cp -a "$ROOT/.config/kdeglobals" "$HOME/.config/kdeglobals"
  log "Installed config: kdeglobals"
fi

# Local share assets
log "Installing local assets ..."
mkdir -p "$HOME/.local/share/backgrounds" "$HOME/.local/share/logos"
copy_dir_contents "$ROOT/.local/share/backgrounds" "$HOME/.local/share/backgrounds"
copy_dir_contents "$ROOT/.local/share/logos" "$HOME/.local/share/logos"
log "Installed wallpapers and logos"

# Local bin scripts
log "Installing helper scripts into ~/.local/bin ..."
mkdir -p "$HOME/.local/bin"
for f in "$ROOT"/.local/bin/*; do
  [ -f "$f" ] || continue
  install -m 0755 "$f" "$HOME/.local/bin/$(basename "$f")"
  log "Installed script: $(basename "$f")"
done

# Ensure waybar helper is executable
chmod +x "$HOME/.config/waybar/scripts/deck-trigger" 2>/dev/null || true

# Patch portable "~" paths to absolute $HOME where tools may not expand it
sed -i "s|~/.local/share/backgrounds/|$HOME/.local/share/backgrounds/|g" "$HOME/.config/hypr/hyprpaper.conf" 2>/dev/null || true
sed -i "s|~/.local/share/logos/|$HOME/.local/share/logos/|g" "$HOME/.config/fastfetch/config.jsonc" 2>/dev/null || true
sed -i "s|~/.config/waybar/scripts/deck-trigger|$HOME/.config/waybar/scripts/deck-trigger|g" "$HOME/.config/waybar/config.jsonc" 2>/dev/null || true

echo
log "Done."
echo "Backup (if any): $BACKUP"
echo
cat << 'NOTE'
Next steps:
  1. Install dependencies (Arch/CachyOS example):
     sudo pacman -S hyprland hyprpaper quickshell waybar dunst fuzzel \
       kitty alacritty foot fish fastfetch btop cava \
       ttf-inter papirus-icon-theme adw-gtk-theme
     # Cursor (AUR): bibata-cursor-theme-bin

  2. Log out and back into your Hyprland session (or reload Hyprland).

Notes:
  - This installs the Graphite rice configs and assets.
  - Existing configs were backed up before replacement.
  - The wallpaper path is set to ~/.local/share/backgrounds/cyberpunk-graphite.jpg
NOTE
