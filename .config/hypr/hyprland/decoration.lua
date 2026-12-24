-- Glassmorphism: rounding, blur, soft shadows, subtle inactive dimming.
local p = require("palette")
local tune = require("hyprland.tuning")

hl.config({
    decoration = {
        rounding         = tune.rounding,
        active_opacity   = tune.active_opacity,
        inactive_opacity = tune.inactive_opacity,

        blur               = {
            enabled          = tune.blur,
            xray             = false,
            special          = false,
            ignore_opacity   = true,   -- blur transparent surfaces (kitty, launchers)
            new_optimizations = true,
            popups           = true,
            input_methods    = true,
            size             = tune.blur_size,      -- moderate values: smooth on RTX 3060 at 240 Hz
            passes           = tune.blur_passes,
            noise            = 0.02,
            contrast         = 0.9,
            brightness       = 0.85,
            vibrancy         = 0.12,
        },

        shadow = {
            enabled        = tune.shadow,
            range          = 18,
            render_power   = 3,
            color          = p.shadow,
            color_inactive = p.shadow_inactive,
            offset         = { 0, 4 },
        },
    },
})
