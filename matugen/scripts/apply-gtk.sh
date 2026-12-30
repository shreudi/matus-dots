#!/bin/bash
set -e

IS_DARK="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$IS_DARK" = "true" ]; then
  GTK_THEME="adw-gtk3-dark"
  COLOR_SCHEME="prefer-dark"
else
  GTK_THEME="adw-gtk3"
  COLOR_SCHEME="prefer-light"
fi

# shellcheck source=resolve-icon-theme.sh
source "$SCRIPT_DIR/resolve-icon-theme.sh"
ICON_THEME="$(resolve_icon_theme "$IS_DARK")"

update_gtk_ini_icon_theme() {
  local ini_path="$1"
  local theme="$2"
  local dir=""
  dir="$(dirname "$ini_path")"
  mkdir -p "$dir"

  if [ ! -f "$ini_path" ]; then
    printf '[Settings]\ngtk-icon-theme-name=%s\n' "$theme" > "$ini_path"
    return 0
  fi

  local target=""
  target="$(readlink -f "$ini_path" 2>/dev/null || printf '%s' "$ini_path")"
  local tmp=""
  tmp="$(mktemp "${target}.XXXXXX")"
  if awk -v val="$theme" '
    BEGIN { in_sec = 0; found_sec = 0; written = 0 }
    /^[[:space:]]*\[.*\][[:space:]]*$/ {
      if (in_sec && !written) {
        print "gtk-icon-theme-name=" val
        written = 1
      }
      sec = $0
      gsub(/^[[:space:]]*|[[:space:]]*$/, "", sec)
      in_sec = (sec == "[Settings]")
      if (in_sec) found_sec = 1
      print $0
      next
    }
    in_sec && /^[[:space:]]*gtk-icon-theme-name[[:space:]]*=/ {
      if (!written) {
        print "gtk-icon-theme-name=" val
        written = 1
      }
      next
    }
    { print $0 }
    END {
      if (!found_sec) {
        print ""
        print "[Settings]"
        print "gtk-icon-theme-name=" val
      } else if (in_sec && !written) {
        print "gtk-icon-theme-name=" val
      }
    }
  ' "$target" > "$tmp"; then
    chmod 644 "$tmp"
    mv "$tmp" "$target"
  else
    rm -f "$tmp"
  fi
}

# Mirror matugen-generated gtk-3.0 css into gtk-4.0
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$CONFIG_HOME/gtk-4.0"
[ -f "$CONFIG_HOME/gtk-3.0/gtk.css" ] && cp "$CONFIG_HOME/gtk-3.0/gtk.css" "$CONFIG_HOME/gtk-4.0/gtk.css"
[ -f "$CONFIG_HOME/gtk-3.0/thunar.css" ] && cp "$CONFIG_HOME/gtk-3.0/thunar.css" "$CONFIG_HOME/gtk-4.0/thunar.css"

# Keep GTK 3 & 4 settings.ini in sync with the resolved icon theme
update_gtk_ini_icon_theme "$CONFIG_HOME/gtk-3.0/settings.ini" "$ICON_THEME"
update_gtk_ini_icon_theme "$CONFIG_HOME/gtk-4.0/settings.ini" "$ICON_THEME"

# Set window button layout based on session
if [ "$XDG_CURRENT_DESKTOP" = "Hyprland" ] || [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
  # Hide window controls in Hyprland
  BUTTON_LAYOUT=":"
else
  # Default GTK layout (menu on left, minimize/maximize/close on right)
  BUTTON_LAYOUT="appmenu:minimize,maximize,close"
fi

# Read by xdg-desktop-portal-gtk's Settings portal (requires gsettings-desktop-schemas + dconf)
if command -v gsettings >/dev/null 2>&1; then
  gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME"
  gsettings set org.gnome.desktop.wm.preferences button-layout "$BUTTON_LAYOUT"
  gsettings set org.gnome.desktop.interface color-scheme "$COLOR_SCHEME"
  gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME"
fi
