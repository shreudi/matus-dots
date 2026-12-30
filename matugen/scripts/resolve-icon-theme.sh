#!/bin/bash
# Shared icon theme resolver for Matushell matugen hooks.
# Sourced by apply-gtk.sh and apply-qtengine.sh.

theme_installed() {
  local theme="$1"
  local root=""
  local data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
  for root in "$data_home/icons" "$HOME/.icons" /usr/local/share/icons /usr/share/icons; do
    if [ -f "$root/$theme/index.theme" ]; then
      return 0
    fi
  done
  return 1
}

resolve_icon_variant() {
  local theme="$1"
  local is_dark="$2"
  local candidate=""

  case "$theme" in
    *-Dark)  [ "$is_dark" = "true" ]  || candidate="${theme%-Dark}-Light" ;;
    *-Light) [ "$is_dark" = "false" ] || candidate="${theme%-Light}-Dark" ;;
    *-dark)  [ "$is_dark" = "true" ]  || candidate="${theme%-dark}-light" ;;
    *-light) [ "$is_dark" = "false" ] || candidate="${theme%-light}-dark" ;;
  esac

  if [ -n "$candidate" ] && theme_installed "$candidate"; then
    printf '%s\n' "$candidate"
    return 0
  fi
  printf '%s\n' "$theme"
}

resolve_icon_theme() {
  local is_dark="$1"
  local default_theme="Papirus-Light"
  [ "$is_dark" = "true" ] && default_theme="Papirus-Dark"

  local state_file="${XDG_CACHE_HOME:-$HOME/.cache}/matushell/icon-theme"
  if [ -f "$state_file" ]; then
    local custom_theme=""
    custom_theme="$(tr -d '\r\n' < "$state_file" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    if [ -n "$custom_theme" ]; then
      resolve_icon_variant "$custom_theme" "$is_dark"
      return 0
    fi
  fi

  if theme_installed "$default_theme"; then
    printf '%s\n' "$default_theme"
    return 0
  fi

  if command -v gsettings >/dev/null 2>&1; then
    local sys_theme=""
    sys_theme="$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null | tr -d "'\"\r\n" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    if [ -n "$sys_theme" ]; then
      resolve_icon_variant "$sys_theme" "$is_dark"
      return 0
    fi
  fi

  printf '%s\n' "$default_theme"
}
