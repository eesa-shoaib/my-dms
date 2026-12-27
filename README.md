# My DMS Customisation

A DankMaterialShell (DMS) setup for Hyprland built around the ES Gilded Charcoal theme. Coal `#0d0e0f` and charcoal `#121415` cover the base surfaces, with slate, ash, and `#282d31` for cards and popups. Borders are graphite `#454d54`, text is warm chalk `#cdc3aa`, and gold `#e8a33d` is used as the secondary accent on icons and selected items. Rust, saffron, and moss cover semantic highlights.

The palette comes from the ES Gilded Charcoal Helix theme. The same colors are used by DMS, GTK, Zed, Discord, and WezTerm.

![Gilded Charcoal wallpaper](assets/gilded-charcoal.png)

## What is in the repo

- `config/es-gilded-charcoal.json`: the DMS custom theme
- `config/settings-patch.json`: DMS settings and bar tweaks applied by the script
- `config/session-patch.json`: wallpaper, weather, and default terminal values
- `config/wezterm/wezterm.lua`: WezTerm config using the theme
- `config/wezterm/es-gilded-charcoal.toml`: WezTerm color scheme
- `assets/gilded-charcoal.png`: wallpaper
- `apply.sh`: installs the theme and patches DMS, WezTerm, and the Hyprland terminal shortcut

## Requirements

Hyprland with DankMaterialShell installed. Start DMS once before running the script so it creates `~/.config/dms/settings.json` and `~/.local/state/dms/session.json`. If DMS runs as `dms.service`, the script uses `systemctl --user` to restart it after applying the changes.

On CachyOS and other Arch-based systems, the script installs missing core packages through `pacman`:

```
hyprland dux-shell wezterm matugen python noto-fonts
```

Other systems are left alone, with a note to install those packages manually. The script needs `python3` for editing JSON.

The WezTerm config uses JetBrains Mono with Noto Sans Arabic fallback and enables Urdu/bidirectional text support. Hyprland Lua config with `dms.binds` and `dms.binds-user` is expected for the `SUPER + T` override.

This was tested on CachyOS with Hyprland, DMS 2.2, and WezTerm.

## Install

```bash
git clone https://github.com/eesa-shoaib/my-dms-customisation.git ~/my-dms-customisation
cd ~/my-dms-customisation
./apply.sh
```

The script installs the theme and wallpaper, then updates the DMS and Hyprland files:

- theme copied to `~/.config/dms/themes/es-gilded-charcoal.json`
- wallpaper copied to `~/Pictures/gilded-charcoal.png`
- WezTerm config copied to `~/.wezterm.lua` and `~/.config/wezterm/wezterm.lua` so it loads whichever path WezTerm checks first
- WezTerm color scheme copied to `~/.config/wezterm/colors/es-gilded-charcoal.toml`
- `settings.json` updated for the custom theme, bar text and icon colors, zero bar spacing and gaps, workspace pills, and the battery icon style
- `session.json` updated with the wallpaper path, Lahore weather (`31.5204,74.3587`), and WezTerm as the default terminal
- `~/.config/hypr/dms/binds-user.lua` updated so `SUPER + T` launches WezTerm in place of Alacritty

Existing files get a timestamped backup next to them, for example `settings.json.bak.20261228-012500`. If `dms.service` is active, the script stops it before patching the session file and starts it again at the end. Hyprland is reloaded when `hyprctl` is available.

The script respects `XDG_CONFIG_HOME` and `XDG_STATE_HOME` for DMS, WezTerm, and Hyprland config paths.

## Manual option

If you only want the theme without the scripted bar and layout changes:

```bash
mkdir -p ~/.config/dms/themes ~/Pictures
cp config/es-gilded-charcoal.json ~/.config/dms/themes/
cp assets/gilded-charcoal.png ~/Pictures/
```

Then open **Settings → Theme & Colors**, choose **Custom**, and select `~/.config/dms/themes/es-gilded-charcoal.json`.

For WezTerm alone:

```bash
mkdir -p ~/.config/wezterm/colors
cp config/wezterm/wezterm.lua ~/.wezterm.lua
cp config/wezterm/wezterm.lua ~/.config/wezterm/wezterm.lua
cp config/wezterm/es-gilded-charcoal.toml ~/.config/wezterm/colors/
```

WezTerm gives `~/.wezterm.lua` priority when both config paths exist, so the script writes both copies.

## After install

Change the weather city in **Settings → Weather → Location** if you are not in Lahore. The location is stored in the session file, not the theme file.

To adjust colors, edit `~/.config/dms/themes/es-gilded-charcoal.json`. DMS reloads the custom theme when the file changes. The WezTerm colors live in `~/.config/wezterm/colors/es-gilded-charcoal.toml`; restart WezTerm windows to pick up config changes.

The theme is single-mode, so the dark colors stay in place if DMS switches between light and dark.

To remove the changes, select another theme in DMS settings or restore the backup files created by the script.
