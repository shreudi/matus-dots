-- Hyprland Lua configuration entry point.
-- Order: scheme bootstrap → variables (with user overrides) → core modules →
-- matushell shell module → user free config.
local home = os.getenv("HOME")
local hypr = home .. "/.config/hypr"
local matus = home .. "/.config/matushell/hypr"
package.path = package.path .. ";" .. hypr .. "/?.lua"

-- User overrides live outside the deployed config dir (in matushell's own
-- config)
os.execute("mkdir -p '" .. matus .. "'")

-- Create a file if it doesn't exist, optionally with initial content
local function maybe_create(file, content)
    local f = io.open(file)

    if f then
        f:close()
        return
    end

    f = io.open(file, "w")
    if f then
        if content then f:write(content) end
        f:close()
    end
end

-- Copy src to dst, but only if dst doesn't already exist
local function maybe_copy(src, dst)
    local out = io.open(dst)
    if out then
        out:close()
        return
    end

    local input = io.open(src, "r")
    if not input then return end

    out = io.open(dst, "w")
    if out then
        out:write(input:read("*a"))
        out:close()
    end
    input:close()
end

-- Maybe set current colours to defaults
maybe_copy(hypr .. "/scheme/default.lua", hypr .. "/scheme/current.lua")

-- User variable overrides, merged over the defaults in variables.lua.
-- Loaded with dofile: their filenames collide with core modules on
-- package.path, and require() would resolve to the deployed defaults first.
maybe_create(matus .. "/variables.lua", "return {}\n")
local overrides = dofile(matus .. "/variables.lua")
if type(overrides) == "table" then
    local vars = require("variables")
    for k, v in pairs(overrides) do
        vars[k] = v
    end
end

-- Ensure shell-override.lua exists and expose cursor overrides early for
-- env/execs without applying monitors/input/cursor config before user hyprland.lua.
maybe_create(
    matus .. "/shell-override.lua",
    '-- Shell-managed Hyprland overrides written by matus.\n'
    .. '-- Loaded after hyprland.lua so Hub settings take precedence.\n'
    .. 'local M = {\n'
    .. '    monitors = {},\n'
    .. '    input = {},\n'
    .. '    cursor = {},\n'
    .. '}\n\n'
    .. 'for _, mon in pairs(M.monitors) do\n'
    .. '    hl.monitor(mon)\n'
    .. 'end\n\n'
    .. 'if next(M.input) ~= nil then\n'
    .. '    hl.config({ input = M.input })\n'
    .. 'end\n\n'
    .. 'if M.cursor.inactive_timeout ~= nil then\n'
    .. '    hl.config({ cursor = { inactive_timeout = M.cursor.inactive_timeout } })\n'
    .. 'end\n\n'
    .. 'return M\n'
)
do
    local f = io.open(matus .. "/shell-override.lua", "r")
    if f then
        local content = f:read("*a")
        f:close()
        local cursor_block = content:match("cursor%s*=%s*(%b{})")
        if cursor_block then
            local _, val_start = cursor_block:find('theme%s*=%s*"')
            if val_start then
                local buf = {}
                local i = val_start + 1
                while i <= #cursor_block do
                    local ch = cursor_block:sub(i, i)
                    if ch == '\\' and i < #cursor_block then
                        buf[#buf + 1] = cursor_block:sub(i + 1, i + 1)
                        i = i + 2
                    elseif ch == '"' then
                        break
                    else
                        buf[#buf + 1] = ch
                        i = i + 1
                    end
                end
                local t = table.concat(buf)
                if t ~= "" then MATUSHELL_CURSOR_THEME = t end
            end
            local s = tonumber(cursor_block:match("size%s*=%s*(%d+)"))
            if s and s > 0 then MATUSHELL_CURSOR_SIZE = s end
        end
    end
end

-- Default monitor conf. Add your own hl.monitor() calls in user/hyprland.lua.
hl.monitor({
    output   = "",
    mode     = "highrr",
    position = "0x0",
    scale    = 1
})

-- Core modules (order matters: settings before binds/rules)
require("hyprland.functions")
require("hyprland.env")
require("hyprland.general")
require("hyprland.input")
require("hyprland.decoration")
require("hyprland.group")
require("hyprland.misc")
require("hyprland.gestures")
require("hyprland.animations")
require("hyprland.execs")
require("hyprland.rules")
require("hyprland.keybinds")

-- Shell module (matushell)
require("shell.matus")

-- Shell override marker so matus daemon can verify Matushell's Lua config is active.
MATUSHELL_OVERRIDE = 1

-- User free config: monitors, extra binds/rules, anything you want
maybe_create(
    matus .. "/hyprland.lua",
    '-- Free-form Hyprland config. Loaded after every core module.\n'
    .. 'local vars   = require("variables")\n'
    .. 'local scheme = require("scheme.current")\n'
    .. 'local fn     = require("hyprland.functions")\n'
)
dofile(matus .. "/hyprland.lua")

-- Shell-managed overrides written by matus (Hub settings take precedence over user config)
dofile(matus .. "/shell-override.lua")
