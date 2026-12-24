-- Calm, short animations. Standard Hyprland behaviour, silver-smooth curves.
local tune = require("hyprland.tuning")
hl.config({
    animations = {
        enabled = true,
    },
})

-- Curves
hl.curve("silverOut",  { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("silverIn",   { type = "bezier", points = { { 0.7, 0 }, { 0.84, 0 } } })
hl.curve("silverMove", { type = "bezier", points = { { 0.25, 0.85 }, { 0.25, 1 } } })
hl.curve("silverFade", { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } })

-- Windows: soft fade + scale in, slightly quicker shrink out, smooth moves
hl.animation({ leaf = "windowsIn",   enabled = true, speed = tune.animation_speed, bezier = "silverOut",  style = "popin 90%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = math.max(1, tune.animation_speed - 1), bezier = "silverIn", style = "popin 94%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = tune.animation_speed, bezier = "silverMove", style = "slide" })

-- Workspaces: standard Hyprland workspace logic, slide + gentle fade
hl.animation({ leaf = "workspaces",      enabled = true, speed = tune.animation_speed, bezier = "silverMove", style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = tune.animation_speed, bezier = "silverMove", style = "slidefadevert 15%" })

-- Layers: bar / launcher / notifications
hl.animation({ leaf = "layersIn",   enabled = true, speed = 4, bezier = "silverOut",  style = "fade" })
hl.animation({ leaf = "layersOut",  enabled = true, speed = 3, bezier = "silverIn",   style = "fade" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 4, bezier = "silverFade" })

-- Misc
hl.animation({ leaf = "fade",    enabled = true, speed = 6, bezier = "silverFade" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 6, bezier = "silverFade" })
hl.animation({ leaf = "border",  enabled = true, speed = 6, bezier = "silverFade" })
