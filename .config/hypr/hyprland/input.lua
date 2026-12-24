-- Keyboard and pointer.
-- Layouts mirror the system X11 layout (localectl: us,ru / grp:alt_shift_toggle).
hl.config({
    input = {
        kb_layout          = "us,ru",
        kb_options         = "grp:alt_shift_toggle",
        numlock_by_default = false,
        sensitivity        = 0.0,
        accel_profile      = "flat",
        force_no_accel     = true,
        repeat_delay       = 250,
        repeat_rate        = 35,
        focus_on_close     = 1,

        touchpad = {
            natural_scroll     = true,
            disable_while_typing = true,
        },
    },

    binds = {
        scroll_event_delay = 0,
    },

    cursor = {
        hotspot_padding = 1,
    },
})
