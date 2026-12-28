#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
CONFIG_DIR="$CONFIG_HOME/dms"
STATE_DIR="$STATE_HOME/dms"

SETTINGS="$CONFIG_DIR/settings.json"
SESSION="$STATE_DIR/session.json"
THEME_SRC="$REPO_DIR/config/es-gilded-charcoal.json"
THEME_DST="$CONFIG_DIR/themes/es-gilded-charcoal.json"
GREETER_THEME_SRC="$REPO_DIR/config/es-gilded-charcoal-greeter.json"
GREETER_THEME_DST="$CONFIG_DIR/themes/es-gilded-charcoal-greeter.json"
GREETER_CACHE_DIR="/var/cache/dms-greeter"
WALLPAPER_SRC="$REPO_DIR/assets/gilded-charcoal.png"
WALLPAPER_DST="$HOME/Pictures/gilded-charcoal.png"
SETTINGS_PATCH="$REPO_DIR/config/settings-patch.json"
SESSION_PATCH="$REPO_DIR/config/session-patch.json"
WEZTERM_DIR="$CONFIG_HOME/wezterm"
WEZTERM_LUA="$WEZTERM_DIR/wezterm.lua"
WEZTERM_ROOT_LUA="$HOME/.wezterm.lua"
WEZTERM_LUA_SRC="$REPO_DIR/config/wezterm/wezterm.lua"
WEZTERM_SCHEME="$WEZTERM_DIR/colors/es-gilded-charcoal.toml"
WEZTERM_SCHEME_SRC="$REPO_DIR/config/wezterm/es-gilded-charcoal.toml"
HYPR_BINDS="$CONFIG_HOME/hypr/dms/binds-user.lua"
TMUX_CONF="$HOME/.tmux.conf"
TMUX_CONF_SRC="$REPO_DIR/config/tmux.conf"
LOCAL_FIXES_SRC="$REPO_DIR/scripts/dms-local-fixes"
LOCAL_FIXES_DST="$HOME/.local/bin/dms-local-fixes"
DMS_DROPIN_SRC="$REPO_DIR/config/systemd/dms.service.d/10-local-fixes.conf"
DMS_DROPIN="$CONFIG_HOME/systemd/user/dms.service.d/10-local-fixes.conf"
PACKAGES=(hyprland dux-shell wezterm matugen python noto-fonts tmux helix)

install_packages() {
  if ! command -v pacman >/dev/null 2>&1; then
    echo "pacman not found; skipping package checks. Install Hyprland, DMS, WezTerm, matugen, and Python with your package manager."
    return
  fi

  local missing=()
  local pkg
  for pkg in "${PACKAGES[@]}"; do
    if ! pacman -Qq "$pkg" >/dev/null 2>&1; then
      missing+=("$pkg")
    fi
  done

  if [[ "${#missing[@]}" -eq 0 ]]; then
    return
  fi

  echo "Installing missing packages: ${missing[*]}"
  if [[ "${EUID}" -eq 0 ]]; then
    pacman -S --needed --noconfirm "${missing[@]}"
  elif command -v sudo >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm "${missing[@]}"
  else
    echo "sudo is required to install: ${missing[*]}" >&2
    exit 1
  fi
}

install_packages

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
if [[ -f "$WEZTERM_LUA" ]]; then
  cp -a "$WEZTERM_LUA" "$WEZTERM_LUA.bak.$stamp"
fi
if [[ -f "$WEZTERM_ROOT_LUA" ]]; then
  cp -a "$WEZTERM_ROOT_LUA" "$WEZTERM_ROOT_LUA.bak.$stamp"
fi
if [[ -f "$HYPR_BINDS" ]]; then
  cp -a "$HYPR_BINDS" "$HYPR_BINDS.bak.$stamp"
fi
if [[ -f "$TMUX_CONF" ]]; then
  cp -a "$TMUX_CONF" "$TMUX_CONF.bak.$stamp"
fi
if [[ -f "$GREETER_THEME_DST" ]]; then
  cp -a "$GREETER_THEME_DST" "$GREETER_THEME_DST.bak.$stamp"
fi
if [[ -f "$LOCAL_FIXES_DST" ]]; then
  cp -a "$LOCAL_FIXES_DST" "$LOCAL_FIXES_DST.bak.$stamp"
fi
if [[ -f "$DMS_DROPIN" ]]; then
  cp -a "$DMS_DROPIN" "$DMS_DROPIN.bak.$stamp"
fi

dms_was_active=0
if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet dms.service 2>/dev/null; then
  dms_was_active=1
  systemctl --user stop dms.service
fi

install -Dm644 "$THEME_SRC" "$THEME_DST"
install -Dm644 "$WALLPAPER_SRC" "$WALLPAPER_DST"
install -Dm644 "$WEZTERM_LUA_SRC" "$WEZTERM_LUA"
install -Dm644 "$WEZTERM_LUA_SRC" "$WEZTERM_ROOT_LUA"
install -Dm644 "$WEZTERM_SCHEME_SRC" "$WEZTERM_SCHEME"
install -Dm644 "$GREETER_THEME_SRC" "$GREETER_THEME_DST"
install -Dm644 "$TMUX_CONF_SRC" "$TMUX_CONF"
install -Dm755 "$LOCAL_FIXES_SRC" "$LOCAL_FIXES_DST"
install -Dm644 "$DMS_DROPIN_SRC" "$DMS_DROPIN"
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user daemon-reload >/dev/null 2>&1 || true
fi

if [[ ! -f "$HYPR_BINDS" ]]; then
  mkdir -p "$(dirname "$HYPR_BINDS")"
  cat > "$HYPR_BINDS" <<'LUA'
-- Your keybinds. dms setup never overwrites this file.
-- Loaded after binds.lua: binding a stock key here replaces it, hl.unbind("SUPER + X") frees it.
LUA
fi

HYPR_BINDS="$HYPR_BINDS" python3 - <<'PY'
import os
import re

path = os.environ["HYPR_BINDS"]
with open(path, encoding="utf-8") as handle:
    lines = handle.read().splitlines()

pattern = re.compile(r'hl\.(?:un)?bind\(\s*["\']SUPER \+ T["\']')
lines = [line for line in lines if not pattern.search(line)]
lines.append('hl.unbind("SUPER + T")')
lines.append('hl.bind("SUPER + T", hl.dsp.exec_cmd("wezterm"))')

with open(path, "w", encoding="utf-8") as handle:
    handle.write("\n".join(lines) + "\n")
PY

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

if [[ -d "$GREETER_CACHE_DIR" && -w "$GREETER_CACHE_DIR" ]]; then
  GREETER_CACHE_DIR="$GREETER_CACHE_DIR" SETTINGS="$SETTINGS" \
  GREETER_THEME_DST="$GREETER_THEME_DST" STATE_DIR="$STATE_DIR" python3 - <<'PY'
import json
import os
import shutil

cache = os.environ["GREETER_CACHE_DIR"]
with open(os.environ["SETTINGS"], encoding="utf-8") as handle:
    settings = json.load(handle)
settings["currentThemeName"] = "custom"
settings["currentThemeCategory"] = "custom"
settings["customThemeFile"] = os.environ["GREETER_THEME_DST"]

settings_tmp = os.path.join(cache, "settings.json.tmp")
with open(settings_tmp, "w", encoding="utf-8") as handle:
    json.dump(settings, handle, indent=2)
    handle.write("\n")
os.chmod(settings_tmp, 0o644)
settings_dst = os.path.join(cache, "settings.json")
if os.path.islink(settings_dst) or os.path.exists(settings_dst):
    os.remove(settings_dst)
os.replace(settings_tmp, settings_dst)

colors_src = os.path.join(os.environ["STATE_DIR"], "dms-colors.json")
colors_dst = os.path.join(cache, "colors.json")
if os.path.exists(colors_src):
    colors_tmp = colors_dst + ".tmp"
    shutil.copyfile(colors_src, colors_tmp)
    os.chmod(colors_tmp, 0o644)
    if os.path.islink(colors_dst) or os.path.exists(colors_dst):
        os.remove(colors_dst)
    os.replace(colors_tmp, colors_dst)
PY
  echo "Greeter login theme: $GREETER_THEME_DST"
else
  echo "Greeter cache directory is not writable; skipped login-screen theme sync."
fi

if [[ -f "$REPO_DIR/scripts/setup-greeter-clock.py" ]]; then
  python3 "$REPO_DIR/scripts/setup-greeter-clock.py" || true
fi

DMS_SHELL_CACHE="${XDG_DATA_HOME:-$HOME/.local/share}/dms-shell"
DMS_SHELL_RUNTIME_ROOT="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/dms-shell"
if [[ -d "$DMS_SHELL_RUNTIME_ROOT" ]]; then
  latest_shell=$(ls -dt "$DMS_SHELL_RUNTIME_ROOT"/* 2>/dev/null | head -n 1 || true)
  if [[ -n "$latest_shell" && -f "$latest_shell/shell.qml" ]]; then
    rm -rf "$DMS_SHELL_CACHE"
    cp -a "$latest_shell" "$DMS_SHELL_CACHE"
  fi
fi
if [[ -f "$DMS_SHELL_CACHE/shell.qml" ]]; then
  "$LOCAL_FIXES_DST" || true
fi

if [[ "$dms_was_active" -eq 1 ]]; then
  systemctl --user start dms.service
  sleep 2
  "$LOCAL_FIXES_DST" || true
  systemctl --user restart dms.service
  sleep 1
  echo "Customisation applied. DMS was restarted."
else
  echo "Customisation applied. Start DMS to load the new theme."
fi

if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  hyprctl reload >/dev/null
fi

if command -v tmux >/dev/null 2>&1 && tmux info >/dev/null 2>&1; then
  tmux source-file "$TMUX_CONF"
fi

echo "Theme: $THEME_DST"
echo "Wallpaper: $WALLPAPER_DST"
echo "WezTerm: $WEZTERM_LUA"
echo "tmux: $TMUX_CONF"
echo "DMS local fixes: $LOCAL_FIXES_DST"
echo "Terminal shortcut: SUPER + T -> wezterm"
echo "Backups use suffix: .bak.$stamp"
