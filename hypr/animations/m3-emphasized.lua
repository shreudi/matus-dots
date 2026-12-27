-- M3 Emphasized. Asymmetric enter/exit curves matching MatusMotion emphasized tokens.
local vars = require("variables")

hl.config({ animations = { enabled = vars.animationsEnabled } })

hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })

-- Window animations
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "emphasizedDecel", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "emphasizedAccel" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "emphasizedDecel" })

-- Workspace animations
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 6,
    bezier = "emphasizedDecel",
    style = vars.workspaceStyle,
})
hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 4,
    bezier = "emphasizedDecel",
    style = "slidefadevert 15%",
})

-- Fade & border animations
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "emphasizedDecel" })
hl.animation({ leaf = "border", enabled = true, speed = 2, bezier = "emphasizedDecel" })

-- Layer animations (panels, bars, tooltips)
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "emphasizedAccel", style = "slide" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 2, bezier = "emphasizedDecel" })
