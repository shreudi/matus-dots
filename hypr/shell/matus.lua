-- Matus shell module: layer rules + global shortcut binds.
local vars             = require("variables")
local fn               = require("hyprland.functions")

-- Flags
local locked           = { locked = true }
local release          = { release = true }
local locked_repeating = { locked = true, repeating = true }

---- Layer rules ----
hl.layer_rule({ match = { namespace = "^matus:.*" }, no_anim = true })
hl.layer_rule({ match = { namespace = "^skwd-paper.*" }, no_anim = true })
hl.layer_rule({ match = { namespace = "^skwd-wall.*" }, no_anim = true })
hl.layer_rule({ name = "matus-blur", match = { namespace = "^matus:.*" }, blur = false, ignore_alpha = 0.0 })
hl.layer_rule({
    match = { namespace = "^matus:(reservation|wallpaper|screencorners|bgwidgets|snip|colorpicker|notifimagecache|adaptiveshadow|overview)$" },
    blur = false,
})
hl.layer_rule({
    name = "matus-overview",
    match = { namespace = "^matus:overview$" },
    blur = false,
    no_anim = true,
    ignore_alpha = 0.0,
})

---- Panels ----
fn.create_bind(vars.kbOverview, hl.dsp.global("matus:overview"))
fn.create_bind(vars.kbHub, hl.dsp.global("matus:hub"))
fn.create_bind(vars.kbNotifications, hl.dsp.global("matus:notificationView"))
fn.create_bind(vars.kbControlCenter, hl.dsp.global("matus:controlCenter"))
fn.create_bind(vars.kbLock, hl.dsp.global("matus:lock"))
fn.create_bind(vars.kbPowerMenu, hl.dsp.global("matus:powerMenu"))
fn.create_bind(vars.kbEditMode, hl.dsp.global("matus:editModeToggle"))

-- Launcher fires on Super let-go
fn.create_bind(vars.kbLauncher, hl.dsp.global("matus:launcher"), release)

---- Popouts & toggles ----
fn.create_bind(vars.kbMediaPlayer, hl.dsp.global("matus:mediaPlayer"))
fn.create_bind(vars.kbSystemMonitor, hl.dsp.global("matus:systemMonitor"))
fn.create_bind(vars.kbToggleDnd, hl.dsp.exec_cmd("matus shell dnd toggle"))
fn.create_bind(vars.kbToggleGamemode, hl.dsp.global("matus:toggleGamemode"))
fn.create_bind(vars.kbToggleKeepAwake, hl.dsp.exec_cmd("matus shell keepawake toggle"))
fn.create_bind(vars.kbThemeToggle, hl.dsp.global("matus:themeToggle"))
fn.create_bind(vars.kbWallpaperCarousel, hl.dsp.global("matus:wallpaperCarousel"))

---- Clipboard & emoji ----
fn.create_bind(vars.kbClipboard, hl.dsp.global("matus:clipboard"))
fn.create_bind(vars.kbEmojiPicker, hl.dsp.global("matus:emoji"))

---- Capture ----
fn.create_bind(vars.kbColorPicker, hl.dsp.global("matus:colorPicker"))
fn.create_bind(vars.kbCaptureText, hl.dsp.global("matus:captureText"))
fn.create_bind(vars.kbScreenshotRegion, hl.dsp.exec_cmd("matus screenshot -r"))
fn.create_bind(vars.kbScreenshotFullscreen, hl.dsp.exec_cmd("matus screenshot"), locked)
fn.create_bind(vars.kbRecordFullscreen, hl.dsp.exec_cmd("matus record"))

---- Brightness / volume via the shell OSD ----
fn.create_bind(vars.kbBrightnessUp, hl.dsp.global("matus:brightnessUp"), locked_repeating)
fn.create_bind(vars.kbBrightnessDown, hl.dsp.global("matus:brightnessDown"), locked_repeating)
fn.create_bind(vars.kbShellVolumeUp, hl.dsp.global("matus:volumeUp"), locked_repeating)
fn.create_bind(vars.kbShellVolumeDown, hl.dsp.global("matus:volumeDown"), locked_repeating)
