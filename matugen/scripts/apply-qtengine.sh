#!/bin/bash
set -e

IS_DARK="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=resolve-icon-theme.sh
source "$SCRIPT_DIR/resolve-icon-theme.sh"
ICON_THEME="$(resolve_icon_theme "$IS_DARK")"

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
