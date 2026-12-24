-- FUTURISTIC MINIMALISM + GLASSMORPHISM
-- Single source of truth for the Hyprland part of the graphite / silver palette.
-- (Waybar, Rofi, Kitty, Dunst and GTK use the same hex values in their own configs.)
return {
    graphite        = "0b0d10",              -- deepest background
    surface         = "101317",              -- base window / bar surface
    text            = "e6eaef",              -- primary text
    silver          = "c9d2dc",              -- silver accent
    silver_soft     = "d5dde6",              -- bright silver (hover / active pill)

    border_active   = "rgba(c9d2dce6)",      -- 1px active window border
    border_inactive = "rgba(cdd8e21f)",      -- 1px inactive border (~12% silver)

    shadow          = "rgba(00000059)",
    shadow_inactive = "rgba(00000033)",
    background      = "rgb(0b0d10)",
}
