# ES Gilded Charcoal for DankMaterialShell

A dark theme for DankMaterialShell (DMS) on Hyprland. Coal `#0d0e0f` and charcoal `#121415` cover the base surfaces, with slate, ash, and `#282d31` used for cards and popups. Borders are graphite `#454d54`, text is warm chalk `#cdc3aa`, and gold `#e8a33d` is kept as the secondary accent for icons and selected items. Rust, saffron, and moss handle errors, info, and other highlights.

The palette comes from the ES Gilded Charcoal Helix theme.

![Gilded Charcoal wallpaper](assets/gilded-charcoal.png)

## What is in the repo

- `config/es-gilded-charcoal.json`: the DMS custom theme
- `config/settings-patch.json`: DMS settings and bar tweaks applied by the script
- `config/session-patch.json`: wallpaper and weather values
- `assets/gilded-charcoal.png`: wallpaper
- `apply.sh`: installs the theme and patches DMS

## Requirements

Hyprland with DankMaterialShell installed. Start DMS once before running the script so it creates `~/.config/dms/settings.json` and `~/.local/state/dms/session.json`. The script also needs `python3`. If DMS runs as `dms.service`, the script uses `systemctl --user` to restart it after applying the changes.

This was tested on CachyOS with Hyprland and DMS 2.2.

## Install

```bash
git clone https://github.com/eesa-shoaib/es-gilded-charcoal-dms.git ~/es-gilded-charcoal-dms
cd ~/es-gilded-charcoal-dms
./apply.sh
```

The script copies the theme to `~/.config/dms/themes/es-gilded-charcoal.json` and the wallpaper to `~/Pictures/gilded-charcoal.png`. It then updates `settings.json` and `session.json`:

- selects the custom theme
- uses neutral text and gold icons on the bar
- sets bar spacing and Hyprland inner/outer gaps to `0`
- makes workspace pills match the bar surface, with the active workspace on the muted gold container
- switches the battery to an icon with percentage and regular widget colors
- sets the wallpaper path
- sets the weather location to Lahore, Pakistan (`31.5204,74.3587`) and disables automatic location

Existing files get a timestamped backup next to them, for example `settings.json.bak.20261228-012500`. If `dms.service` is active, the script stops it before patching the session file and starts it again at the end.

The script respects `XDG_CONFIG_HOME` and `XDG_STATE_HOME`.

## Manual option

If you only want the theme without the scripted bar and layout changes:

```bash
mkdir -p ~/.config/dms/themes ~/Pictures
cp config/es-gilded-charcoal.json ~/.config/dms/themes/
cp assets/gilded-charcoal.png ~/Pictures/
```

Then open **Settings → Theme & Colors**, choose **Custom**, and select `~/.config/dms/themes/es-gilded-charcoal.json`.

## After install

Change the weather city in **Settings → Weather → Location** if you are not in Lahore. The location is stored in the session file, not the theme file.

To adjust colors, edit `~/.config/dms/themes/es-gilded-charcoal.json`. DMS reloads the custom theme when the file changes. The theme is single-mode, so the dark colors stay in place if DMS switches between light and dark.

To remove the theme, select another theme in DMS settings or restore the backup files created by the script.
