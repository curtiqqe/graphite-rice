-- Window and layer rules.

-- Small utility windows: floating, centered, 50% x 60% of the screen.
hl.window_rule({
    match = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|com\\.saivert\\.pwvucontrol|nwg-look|nm-connection-editor|blueman-manager)$" },
    float  = true,
    center = true,
    size   = "(monitor_w*0.5) (monitor_h*0.6)",
})

-- Terminals always open as tiled windows, so they share the screen with other
-- windows instead of floating over them. A floating terminal can still be
-- toggled explicitly with SUPER + ALT + Space.
hl.window_rule({
    name  = "graphite-terminal-tiled",
    match = { class = "^(Alacritty|kitty|org\\.wezterm\\.WezTerm|foot)$" },
    tile  = true,
    float = false,
})

-- Xwayland popups / tooltips: smaller rounding, no shadow or blur.
hl.window_rule({
    match = { xwayland = true, title = "win[0-9]+" },
    rounding  = 8,
    no_shadow = true,
    no_blur   = true,
    opaque    = true,
})

-- Layers ---------------------------------------------------------------------
-- Blur behind translucent layers (waybar, rofi). ignore_alpha keeps the blur
-- from bleeding past rounded corners / transparent margins.
hl.layer_rule({ match = { namespace = "waybar" },  blur = true, ignore_alpha = 0.25, animation = "fade" })
hl.layer_rule({ match = { namespace = "rofi" },    blur = true, ignore_alpha = 0.25, animation = "fade" })
hl.layer_rule({ match = { namespace = "graphite-dashboard" }, blur = true, ignore_alpha = 0.25, animation = "fade" })
hl.layer_rule({ match = { namespace = "notifications" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "selection" }, animation = "fade" })
