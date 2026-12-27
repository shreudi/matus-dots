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
    .. '    windows = {},\n'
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
local shell_override = dofile(matus .. "/shell-override.lua")
local win_overrides = (type(shell_override) == "table" and type(shell_override.windows) == "table")
    and shell_override.windows
    or {}

if next(win_overrides) ~= nil then
    local function pick(src, keys)
        if type(src) ~= "table" then return nil end
        local dst = {}
        for _, k in ipairs(keys) do
            if src[k] ~= nil then dst[k] = src[k] end
        end
        return next(dst) ~= nil and dst or nil
    end

    local cfg = {}

    local general = {}
    if win_overrides.tiling_layout ~= nil then general.layout = win_overrides.tiling_layout end
    if win_overrides.gaps_in ~= nil then general.gaps_in = win_overrides.gaps_in end
    if win_overrides.gaps_out ~= nil then general.gaps_out = win_overrides.gaps_out end
    if win_overrides.gaps_workspaces ~= nil then general.gaps_workspaces = win_overrides.gaps_workspaces end
    if win_overrides.border_size ~= nil then general.border_size = win_overrides.border_size end
    local general_col = {}
    local scheme = require("scheme.current")
    local function resolve_border(val, alpha)
        if val == nil or val == "" then return nil end
        if scheme[val] ~= nil then
            return "rgba(" .. scheme[val] .. alpha .. ")"
        end
        return val
    end
    local active_b = resolve_border(win_overrides.active_border, "e6")
    local inactive_b = resolve_border(win_overrides.inactive_border, "1a")
    if active_b ~= nil then general_col.active_border = active_b end
    if inactive_b ~= nil then general_col.inactive_border = inactive_b end
    if next(general_col) ~= nil then general.col = general_col end
    if next(general) ~= nil then cfg.general = general end

    cfg.dwindle = pick(win_overrides.dwindle, {
        "preserve_split", "smart_split", "smart_resizing",
    })
    cfg.master = pick(win_overrides.master, {
        "mfact", "orientation", "new_status",
    })
    cfg.scrolling = pick(win_overrides.scrolling, {
        "column_width", "fullscreen_on_one_column", "focus_fit_method",
        "follow_focus", "follow_min_visible", "explicit_column_widths", "direction",
    })

    local decoration = {}
    if win_overrides.rounding ~= nil then decoration.rounding = win_overrides.rounding end
    if win_overrides.rounding_power ~= nil then decoration.rounding_power = win_overrides.rounding_power end
    if win_overrides.active_opacity ~= nil then decoration.active_opacity = win_overrides.active_opacity end
    if win_overrides.inactive_opacity ~= nil then decoration.inactive_opacity = win_overrides.inactive_opacity end
    decoration.blur = pick(win_overrides.blur, {
        "enabled", "size", "passes", "xray", "special", "popups", "input_methods",
        "noise", "brightness", "contrast", "vibrancy", "vibrancy_darkness",
    })
    decoration.shadow = pick(win_overrides.shadow, {
        "enabled", "range", "render_power", "offset",
    })
    decoration.motion_blur = pick(win_overrides.motion_blur, {
        "enabled", "samples",
    })
    decoration.wobble = pick(win_overrides.wobble, {
        "enabled", "mesh", "stiffness", "damping", "mass", "intensity",
        "value_epsilon", "velocity_epsilon",
    })
    if next(decoration) ~= nil then cfg.decoration = decoration end

    if next(cfg) ~= nil then
        hl.config(cfg)
    end

    if win_overrides.animation_profile ~= nil
        or win_overrides.animation_speed ~= nil
        or win_overrides.workspace_style ~= nil
    then
        require("hyprland.animations").apply(win_overrides)
    elseif win_overrides.animations_enabled ~= nil then
        hl.config({ animations = { enabled = win_overrides.animations_enabled } })
    end
end

require("hyprland.rules").apply_overrides(win_overrides)
