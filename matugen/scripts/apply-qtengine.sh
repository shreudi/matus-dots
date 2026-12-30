#!/bin/bash
set -e

IS_DARK="$1"

if [ "$IS_DARK" = "true" ]; then
  ICON_THEME="Papirus-Dark"
else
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

# Patch qtengine config.json with the resolved icon theme without clobbering other keys.
QTENGINE_CFG="${QTENGINE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/qtengine/config.json}"
if [ -f "$QTENGINE_CFG" ]; then
  if command -v jq >/dev/null 2>&1; then
    QTENGINE_TARGET="$(readlink -f "$QTENGINE_CFG" 2>/dev/null || printf '%s' "$QTENGINE_CFG")"
    QTENGINE_TMP="$(mktemp "${QTENGINE_TARGET}.XXXXXX")"
    if jq --arg theme "$ICON_THEME" '.theme = ((.theme // {}) + {iconTheme: $theme})' "$QTENGINE_TARGET" > "$QTENGINE_TMP"; then
      mv "$QTENGINE_TMP" "$QTENGINE_TARGET"
    else
      rm -f "$QTENGINE_TMP"
    fi
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$QTENGINE_CFG" "$ICON_THEME" <<'PY'
import json, os, sys, tempfile
from pathlib import Path

cfg = Path(sys.argv[1]).resolve()
theme = sys.argv[2]
try:
    data = json.loads(cfg.read_text(encoding="utf-8"))
except (OSError, ValueError):
    sys.exit(0)
if not isinstance(data, dict):
    sys.exit(0)
theme_obj = data.get("theme")
if not isinstance(theme_obj, dict):
    theme_obj = {}
    data["theme"] = theme_obj
theme_obj["iconTheme"] = theme
fd, tmp = tempfile.mkstemp(dir=cfg.parent, prefix=".qtengine-")
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    os.replace(tmp, cfg)
except OSError:
    os.unlink(tmp)
PY
  fi
fi
