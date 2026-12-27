# My DMS Customisation

ES Gilded Charcoal setup for DankMaterialShell on Hyprland. Coal and charcoal surfaces, off-white text, moss and gold icons/accents, gold-underlined active workspace, semantic warning colors, plus a matching WezTerm theme, tmux config, wallpaper, and zero window gaps.

![Gilded Charcoal wallpaper](assets/gilded-charcoal.png)

## Install

Run this after DMS has started once:

```bash
git clone https://github.com/eesa-shoaib/my-dms.git ~/my-dms
cd ~/my-dms
./apply.sh
```

On CachyOS/Arch the script installs missing packages first: `hyprland`, `dux-shell`, `wezterm`, `matugen`, `python`, `noto-fonts`, `tmux`, `helix`.

It applies:

- DMS theme, wallpaper, bar and gap settings, Lahore weather
- DMS local fixes: readable OSD and sliders, battery/CPU warning colors, active workspace underline, and media/battery icon fixes
- Matching lock-screen and boot login/greeter theme with high-contrast text and a layered gold/moss overlapping clock
- WezTerm config and the `es-gilded-charcoal` theme
- tmux config at `~/.tmux.conf`
- `SUPER + T` bound to WezTerm in `~/.config/hypr/dms/binds-user.lua`

Existing files are backed up with a `.bak.<timestamp>` suffix. Change the weather city in **Settings → Weather → Location**. Restart WezTerm and run `tmux source-file ~/.tmux.conf` after the script.
