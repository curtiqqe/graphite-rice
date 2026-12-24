-- Miscellaneous compositor options.
local p = require("palette")

hl.config({
    misc = {
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,
        disable_hyprland_logo        = true,
        force_default_wallpaper      = 0,
        focus_on_activate            = true,
        allow_session_lock_restore   = true,
        session_lock_xray            = true,
        middle_click_paste           = false,
        on_focus_under_fullscreen    = 2,
        background_color             = p.background,
    },

    debug = {
        error_position = 1,
    },
})
