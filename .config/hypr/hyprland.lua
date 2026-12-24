-- ============================================================================
--  Hyprland entry point  |  FUTURISTIC MINIMALISM + GLASSMORPHISM
--  ~/.config/hypr/hyprland.lua
--
--  Structure (all editable, one concern per file):
--    palette.lua              graphite / silver palette
--    hyprland/env.lua         toolkit & session environment
--    hyprland/general.lua     layout, gaps, borders
--    hyprland/decoration.lua  rounding, blur, shadows, opacity
--    hyprland/animations.lua  curves and animation timings
--    hyprland/input.lua       keyboard layouts, repeat, touchpad
--    hyprland/misc.lua        compositor misc options
--    hyprland/rules.lua       window / layer rules
--    hyprland/keybinds.lua    standard Hyprland keybindings
--    hyprland/execs.lua       what starts with the session
-- ============================================================================

local home = os.getenv("HOME")
package.path = package.path .. ";" .. home .. "/.config/hypr/?.lua"

-- Monitor: Xiaomi Mi Monitor on DP-2 runs at its native 1920x1080 @ 240 Hz.
-- The empty-output rule keeps any other display working with its preferred mode.
hl.monitor({ output = "DP-2", mode = "1920x1080@240", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

require("hyprland.env")
require("hyprland.general")
require("hyprland.decoration")
require("hyprland.animations")
require("hyprland.input")
require("hyprland.misc")
require("hyprland.rules")
require("hyprland.keybinds")
require("hyprland.custom-binds")
require("hyprland.execs")
