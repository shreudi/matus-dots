-- M3 Standard. Clean curves without overshoot using MatusMotion standard tokens.
local vars = require("variables")

hl.config({ animations = { enabled = vars.animationsEnabled } })

-- Standard easing curves
hl.curve("standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.curve("standardDecel", { type = "bezier", points = { { 0, 0 }, { 0, 1 } } })
hl.curve("standardAccel", { type = "bezier", points = { { 0.3, 0 }, { 1, 1 } } })

-- Window animations
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "standardDecel", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "standardAccel" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "standard" })

-- Workspace animations
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 6,
    bezier = "standardDecel",
    style = vars.workspaceStyle,
})
hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 3,
    bezier = "standardDecel",
    style = "slidefadevert 15%",
})

-- Fade & border animations
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "standard" })
hl.animation({ leaf = "border", enabled = true, speed = 2, bezier = "standard" })

-- Layer animations (panels, bars, tooltips)
hl.animation({ leaf = "layersIn", enabled = true, speed = 2, bezier = "standardDecel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "standardAccel", style = "slide" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 2, bezier = "standard" })
