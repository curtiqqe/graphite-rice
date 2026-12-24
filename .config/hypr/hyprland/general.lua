-- Layout, gaps and borders.
local p = require("palette")
local tune = require("hyprland.tuning")

hl.config({
    general = {
        layout          = "dwindle",
        allow_tearing   = false,

        gaps_workspaces = 10,
        gaps_in         = tune.gaps_in,
        gaps_out        = tune.gaps_out,
        border_size     = 1,

        col             = {
            active_border   = p.border_active,
            inactive_border = p.border_inactive,
        },
    },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
        smart_resizing = true,
    },
})
