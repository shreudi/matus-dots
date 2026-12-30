#!/bin/bash
set -e

IS_DARK="$1"

if [ "$IS_DARK" = "true" ]; then
  GTK_THEME="adw-gtk3-dark"
  COLOR_SCHEME="prefer-dark"
  ICON_THEME="Papirus-Dark"
else
  GTK_THEME="adw-gtk3"
  COLOR_SCHEME="prefer-light"
  ICON_THEME="Papirus-Light"
fi

# Respect matus's custom icon theme (and resolve -Dark/-Light siblings).
resolve_icon_variant() {
  local theme="$1"
  local is_dark="$2"
  local candidate=""
  local root=""
  local data_home="${XDG_DATA_HOME:-$HOME/.local/share}"

  case "$theme" in
    *-Dark)  [ "$is_dark" = "true" ]  || candidate="${theme%-Dark}-Light" ;;
    *-Light) [ "$is_dark" = "false" ] || candidate="${theme%-Light}-Dark" ;;
    *-dark)  [ "$is_dark" = "true" ]  || candidate="${theme%-dark}-light" ;;
    *-light) [ "$is_dark" = "false" ] || candidate="${theme%-light}-dark" ;;
  esac

  if [ -n "$candidate" ]; then
    for root in "$data_home/icons" "$HOME/.icons" /usr/local/share/icons /usr/share/icons; do
      if [ -f "$root/$candidate/index.theme" ]; then
        printf '%s\n' "$candidate"
        return 0
      fi
    done
  fi
  printf '%s\n' "$theme"
}

ICON_STATE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/matushell/icon-theme"
if [ -f "$ICON_STATE_FILE" ]; then
  CUSTOM_ICON_THEME="$(tr -d '\r\n' < "$ICON_STATE_FILE" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  if [ -n "$CUSTOM_ICON_THEME" ]; then
    ICON_THEME="$(resolve_icon_variant "$CUSTOM_ICON_THEME" "$IS_DARK")"
  fi
fi

# Mirror matugen-generated gtk-3.0 css into gtk-4.0
mkdir -p "$HOME/.config/gtk-4.0"
[ -f "$HOME/.config/gtk-3.0/gtk.css" ] && cp "$HOME/.config/gtk-3.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
[ -f "$HOME/.config/gtk-3.0/thunar.css" ] && cp "$HOME/.config/gtk-3.0/thunar.css" "$HOME/.config/gtk-4.0/thunar.css"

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
