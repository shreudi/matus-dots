local vars = require("variables")

local home = os.getenv("HOME")
if home then
    local path = os.getenv("PATH") or ""
    hl.env("PATH", home .. "/.cargo/bin:" .. home .. "/.local/bin:" .. path)
end

-- Cursor
local cursorTheme = MATUSHELL_CURSOR_THEME or vars.cursorTheme
local cursorSize = MATUSHELL_CURSOR_SIZE or vars.cursorSize
hl.env("HYPRCURSOR_THEME", cursorTheme)
hl.env("XCURSOR_THEME", cursorTheme)
hl.env("HYPRCURSOR_SIZE", cursorSize)
hl.env("XCURSOR_SIZE", cursorSize)

-- Themes
hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
hl.env("QT_QPA_PLATFORMTHEME_QT6", "qtengine")
hl.env("QS_ICON_THEME", "Papirus")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")

-- Toolkit backends
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland,x11,windows")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- XDG specifications
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Others
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")

-- NVIDIA hardware optimization & explicit sync (ignored on non-NVIDIA systems)
hl.env("OGL_DEDICATED_HW_STATE_PER_CONTEXT", "1")
hl.env("NVD_BACKEND", "direct")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("LIBVA_DRIVER_NAME", "nvidia")

-- VMware's svga3d cannot finish Hyprland's page flips — black desktop with
-- a live cursor. The DRI override does the real work: aquamarine's EGL path
-- ignores LIBGL_ALWAYS_SOFTWARE and keeps picking svga3d without it.
if vars.isVMware then
    hl.env("LIBGL_ALWAYS_SOFTWARE", "1")
    hl.env("GALLIUM_DRIVER", "llvmpipe")
    hl.env("MESA_LOADER_DRIVER_OVERRIDE", "llvmpipe")
    hl.env("WLR_NO_HARDWARE_CURSORS", "1")
end
