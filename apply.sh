#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/dms"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dms"

SETTINGS="$CONFIG_DIR/settings.json"
SESSION="$STATE_DIR/session.json"
THEME_SRC="$REPO_DIR/config/es-gilded-charcoal.json"
THEME_DST="$CONFIG_DIR/themes/es-gilded-charcoal.json"
WALLPAPER_SRC="$REPO_DIR/assets/gilded-charcoal.png"
WALLPAPER_DST="$HOME/Pictures/gilded-charcoal.png"
SETTINGS_PATCH="$REPO_DIR/config/settings-patch.json"
SESSION_PATCH="$REPO_DIR/config/session-patch.json"

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required to apply the DMS settings." >&2
  exit 1
fi

if [[ ! -f "$SETTINGS" || ! -f "$SESSION" ]]; then
  echo "DMS config was not found." >&2
  echo "Start DankMaterialShell once, then run this script again." >&2
  echo "Expected: $SETTINGS and $SESSION" >&2
  exit 1
fi

stamp="$(date +%Y%m%d-%H%M%S)"
cp -a "$SETTINGS" "$SETTINGS.bak.$stamp"
cp -a "$SESSION" "$SESSION.bak.$stamp"

dms_was_active=0
if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet dms.service 2>/dev/null; then
  dms_was_active=1
  systemctl --user stop dms.service
fi

install -Dm644 "$THEME_SRC" "$THEME_DST"
install -Dm644 "$WALLPAPER_SRC" "$WALLPAPER_DST"

SETTINGS="$SETTINGS" SESSION="$SESSION" THEME_DST="$THEME_DST" WALLPAPER_DST="$WALLPAPER_DST" \
SETTINGS_PATCH="$SETTINGS_PATCH" SESSION_PATCH="$SESSION_PATCH" python3 - <<'PY'
import json
import os


def load_json(path):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def save_json(path, data):
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as handle:
        json.dump(data, handle, indent=2)
        handle.write("\n")
    os.replace(tmp, path)


settings_path = os.environ["SETTINGS"]
session_path = os.environ["SESSION"]
settings_patch = load_json(os.environ["SETTINGS_PATCH"])
session_patch = load_json(os.environ["SESSION_PATCH"])

settings = load_json(settings_path)
settings.update(settings_patch["topLevel"])
settings["customThemeFile"] = os.environ["THEME_DST"]

bar_patch = settings_patch.get("bar", {})
widget_patch = settings_patch.get("widgets", {})

for bar in settings.get("barConfigs", []):
    bar.update(bar_patch)
    for side in ("leftWidgets", "centerWidgets", "rightWidgets"):
        widgets = bar.get(side, [])
        for index, widget in enumerate(widgets):
            if isinstance(widget, dict):
                widget_id = widget.get("id")
            elif isinstance(widget, str):
                widget_id = widget
            else:
                continue
            if widget_id not in widget_patch:
                continue
            if isinstance(widget, str):
                widget = {"id": widget_id, "enabled": True}
                widgets[index] = widget
            widget.update(widget_patch[widget_id])

save_json(settings_path, settings)

session = load_json(session_path)
session.update(session_patch)
session["wallpaperPath"] = os.environ["WALLPAPER_DST"]
recent = session.get("recentWallpapers")
if isinstance(recent, list):
    recent = [path for path in recent if path != os.environ["WALLPAPER_DST"]]
    recent.insert(0, os.environ["WALLPAPER_DST"])
    session["recentWallpapers"] = recent[:10]

save_json(session_path, session)
PY

if [[ "$dms_was_active" -eq 1 ]]; then
  systemctl --user start dms.service
  sleep 1
  echo "ES Gilded Charcoal applied. DMS was restarted."
else
  echo "ES Gilded Charcoal applied. Start DMS to load the new theme."
fi

echo "Theme: $THEME_DST"
echo "Wallpaper: $WALLPAPER_DST"
echo "Backups: $SETTINGS.bak.$stamp and $SESSION.bak.$stamp"
