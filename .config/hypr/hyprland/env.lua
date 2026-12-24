-- Toolkit & session environment.
-- NVIDIA: the proprietary driver is used as-is (nvidia_drm modeset, EGL on Wayland).
-- No forced GBM / GLX / __GL_* overrides are applied here on purpose.

-- Cursor
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")

-- Qt (qtengine reads ~/.config/qtengine/config.json -> graphite.colors)
hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- GTK / Electron / SDL / Java on Wayland
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("SDL_VIDEODRIVER", "wayland,x11,windows")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")

-- XDG session identification
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Default browser (also kept in sync with ~/.config/mimeapps.list)
hl.env("BROWSER", "chromium")
