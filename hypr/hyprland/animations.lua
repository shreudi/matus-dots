-- Animation profile loader. The active profile is set by the animationProfile
-- variable (see variables.lua / user/variables.lua / shell-override.lua).
local vars = require("variables")

local profiles = { "m3-expressive", "m3-hybrid", "m3-standard", "simple" }

local function resolve_profile(profile)
    for _, name in ipairs(profiles) do
        if name == profile then
            return name
        end
    end
    return "m3-hybrid" -- Fallback for an unknown animationProfile
end

local function load_profile(name)
    local path = "animations." .. name
    package.loaded[path] = nil
    return require(path)
end

local function apply(win_overrides)
    local w = type(win_overrides) == "table" and win_overrides or {}
    if w.animations_enabled ~= nil then vars.animationsEnabled = w.animations_enabled end
    if w.animation_profile ~= nil then vars.animationProfile = w.animation_profile end
    if w.animation_speed ~= nil then vars.animationSpeed = w.animation_speed end
    if w.workspace_style ~= nil then vars.workspaceStyle = w.workspace_style end

    load_profile(resolve_profile(vars.animationProfile))
end

apply()

return {
    apply = apply,
}
