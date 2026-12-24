-- Session startup. Everything here is started exactly once per Hyprland start.
hl.on("hyprland.start", function()
    -- Desktop components
    hl.exec_cmd("hyprpaper")   -- static wallpaper (hyprpaper.conf)
    hl.exec_cmd("waybar")      -- top bar
    hl.exec_cmd("dunst")       -- notification daemon

    -- Authentication / keyring
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    -- Clipboard history (text + images)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Housekeeping: drop trash entries older than 30 days
    hl.exec_cmd("trash-empty 30")

    -- Cursor + GTK theme consistency (Hyprland, GTK3/GTK4, libadwaita apps)
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Ice")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface font-name 'Inter 10.5'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface document-font-name 'Inter 10.5'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10.5'")
end)
