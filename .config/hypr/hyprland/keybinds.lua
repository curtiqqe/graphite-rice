-- Keybindings. Standard Hyprland logic:
--   SUPER + 1..0          focus workspace 1..10
--   SUPER + SHIFT + 1..0  move window to workspace 1..10
--   SUPER + wheel / PgUp PgDn  previous / next workspace
--   SUPER + S             toggle the single special (scratchpad) workspace

local locked    = { locked = true }
local repeat_   = { repeating = true }
local locked_rep = { locked = true, repeating = true }
local mouse     = { mouse = true }

-- Applications ---------------------------------------------------------------
hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + Space",  hl.dsp.exec_cmd("rofi -show drun"), { release = true })
hl.bind("SUPER + D",      hl.dsp.exec_cmd("~/.local/bin/toggle-graphite-dashboard"), { release = true })
hl.bind("SUPER + B",      hl.dsp.exec_cmd("chromium"))
hl.bind("SUPER + E",      hl.dsp.exec_cmd("dolphin"))

-- Windows --------------------------------------------------------------------
hl.bind("SUPER + W",            hl.dsp.window.close())
hl.bind("SUPER + Q",            hl.dsp.window.close())
hl.bind("SUPER + F",            hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + ALT + Space",  hl.dsp.window.float())
hl.bind("SUPER + Z",            hl.dsp.window.drag(),   mouse)
hl.bind("SUPER + X",            hl.dsp.window.resize(), mouse)
hl.bind("SUPER + mouse:272",    hl.dsp.window.drag(),   mouse)
hl.bind("SUPER + mouse:273",    hl.dsp.window.resize(), mouse)

-- Focus / move window with arrow keys
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind("SUPER + " .. dir,         hl.dsp.focus({ direction = dir }))
    hl.bind("SUPER + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

-- Workspaces -----------------------------------------------------------------
for i = 1, 10 do
    local key = i % 10 -- workspace 10 is on the 0 key
    hl.bind("SUPER + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "+1" }), mouse)
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "-1" }), mouse)
hl.bind("SUPER + Page_Down",  hl.dsp.focus({ workspace = "+1" }), repeat_)
hl.bind("SUPER + Page_Up",    hl.dsp.focus({ workspace = "-1" }), repeat_)

hl.bind("SUPER + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "+1" }), mouse)
hl.bind("SUPER + SHIFT + mouse_up",   hl.dsp.window.move({ workspace = "-1" }), mouse)

-- Single special (scratchpad) workspace
hl.bind("SUPER + S",         hl.dsp.workspace.toggle_special("special"))
hl.bind("SUPER + ALT + S",   hl.dsp.window.move({ workspace = "special:special" }))

-- Utilities ------------------------------------------------------------------
hl.bind("Print",      hl.dsp.exec_cmd("~/.local/bin/screenshot-region"), locked)
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("~/.local/bin/screenshot-region"), locked)
hl.bind("SUPER + V",  hl.dsp.exec_cmd("~/.local/bin/clipboard-history"), locked)
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind("SUPER + ALT + V",   hl.dsp.exec_cmd("pavucontrol"))

-- Media keys -----------------------------------------------------------------
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"),       locked)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"),   locked)
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"),       locked)

-- Volume ---------------------------------------------------------------------
hl.bind("XF86AudioMute",    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), locked_rep)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), locked_rep)

-- Brightness -----------------------------------------------------------------
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -q set 5%+"), locked_rep)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -q set 5%-"), locked_rep)
