-- Managed by Graphite Command Center → Binds.
-- Each entry is { keys = "...", command = "...", label = "..." }.
-- This table starts empty; default bindings stay in keybinds.lua.
-- The Command Center rewrites only the table between the markers below.

local custom_binds = {
-- BEGIN GRAPHITE CUSTOM BINDS
-- END GRAPHITE CUSTOM BINDS
}

for _, item in ipairs(custom_binds) do
    local options = { release = true }
    hl.bind(item.keys, hl.dsp.exec_cmd(item.command), options)
end
