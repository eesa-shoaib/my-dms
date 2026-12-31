# Rice Snapshot — ES Gilded Charcoal / DMS on Hyprland

Snapshot date: 2026-12-31
Repository: `https://github.com/eesa-shoaib/my-dms.git` (`main`)
Target host: CachyOS Linux (Arch-based), Hyprland, DankMaterialShell (`dux-shell` / DMS), WezTerm.

This file is the handoff for recreating the rice on a fresh machine. The repository itself is the source of truth: `apply.sh`, `config/`, `scripts/`, and `assets/` contain the exact files and patches. Read this file first, then clone the repo and run `apply.sh`.

## Outcome / Visual Identity

Theme name: **ES Gilded Charcoal**.

- Charcoal palette:
  - background / coal: `#0d0e0f`
  - surface / slate: `#171a1c`
  - raised surfaces: `#1e2224` and `#282d31`
  - active/selected block: `#090a0b` (neutral dark, **replaces old `#0d0b08` everywhere**)
  - outline: `#343b41`
- Accents:
  - gold: `#e8a33d`
  - moss: `#7eab6a`
  - off-white text: `#f2efe8`
  - soft white secondary text: `#c9c5bc`
  - error/red: `#ff5555`
  - warning/orange: `#ff9933`
  - info: `#de7b2f`
  - success/charging: `#7eab6a`

Important rule: do **not** reuse `#0d0b08` (the old gold-black mix) in any widget. Use `#090a0b` for dark selected/active blocks and charcoal surfaces for background.

Strict UI behavior:
- Body fonts: off-white `#f2efe8` / soft white `#c9c5bc`.
- Icons and accents: moss normally, gold when active/selected.
- Active/selected buttons and blocks: dark neutral `#090a0b` with gold icon/text.
- Top dashboard tabs: selected tab uses gold icon **and** gold label; no selected-tab background highlight box.
- Workspace bar: selected workspace is only the neutral dark `#090a0b` block; same font size and off-white text as other workspaces; no gold underline or special active text color.
- `Clear All` in notifications is error red `#ff5555` with dark text.
- Battery warning colors: normal/plugged gold, charging moss, low battery red (`batteryColorMode = lowcharging`).
- CPU/memory high-usage numbers/icons turn warning orange/red (`Theme.tempWarning` / `Theme.tempDanger`).
- Lock and greeter clocks use a layered **overlap** clock: gold face `#e8a33d` with moss `#7eab6a` shadow.

## Files in This Repository

- `apply.sh` — idempotent installer; run after DMS has started at least once.
- `README.md` — short user-facing summary.
- `config/es-gilded-charcoal.json` — session DMS custom theme.
- `config/es-gilded-charcoal-greeter.json` — boot greeter custom theme (separate because greeter needs gold primary / light outline for contrast).
- `config/settings-patch.json` — DMS settings merged by `apply.sh`.
- `config/session-patch.json` — wallpaper path, weather location `Lahore, Pakistan`, terminal override WezTerm.
- `config/wezterm/wezterm.lua` — WezTerm config; uses JetBrains Mono + Noto Sans Arabic fallback, font size 14, bidi enabled, `es-gilded-charcoal` color scheme, minimal tab bar, 10px padding.
- `config/wezterm/es-gilded-charcoal.toml` — WezTerm palette (same charcoal/moss/gold family).
- `config/tmux.conf` — truecolor, zsh default shell, mouse, base-index 1, clean status bar.
- `config/systemd/dms.service.d/10-local-fixes.conf` — systemd user drop-in for DMS:
  - `Environment=DMS_SHELL_DIR=%h/.local/share/dms-shell`
  - `ExecStartPost=%h/.local/bin/dms-local-fixes`
- `scripts/dms-local-fixes` — Python script applying all local QML patches to DMS shell files idempotently.
- `scripts/setup-greeter-clock.py` — creates the greeter QML override with the overlap clock.
- `assets/gilded-charcoal.png` — wallpaper.

## Recreate on a New System (AI Runbook)

1. **Clone the repo** to `~/my-dms`.
2. **Install dependencies** (Arch/CachyOS names; `apply.sh` can install them):
   `hyprland`, `dux-shell`, `wezterm`, `matugen`, `python`, `noto-fonts`, `tmux`, `helix`.
   Also needed for the boot greeter: `greetd` and the `dms-greeter` / `dux-greeter` package providing `/usr/bin/dms-greeter` and `/usr/share/quickshell/dms-greeter`.
   For WezTerm fonts, install `ttf-jetbrains-mono` / Noto Arabic fonts if missing. `jq` is used by `/usr/bin/dms-greeter`.
3. **Start DMS once** as the normal user so `~/.config/dms/settings.json` and `~/.local/state/dms/session.json` exist; then configure/start Hyprland so DMS is the active shell. `apply.sh` refuses to run without those files.
4. Ensure the user is in the `greeter` group if using the boot greeter (`usermod -aG greeter <user>`; may require relogin). `/var/cache/dms-greeter` must be group-writable by `greeter` (usually `drwxrws--- greeter:greeter`).
5. **Boot greeter system files** (root-owned, not installed by `apply.sh`; copy manually with sudo):
   - `/etc/greetd/config.toml` default session:
     ```toml
     [terminal]
     vt = 1
     [default_session]
     command = "/usr/bin/dms-greeter --command hyprland --cache-dir /var/cache/dms-greeter --config /etc/greetd/dms-hypr.lua"
     user = "greeter"
     ```
   - `/etc/greetd/dms-hypr.lua`:
     ```lua
     hl.env("DMS_RUN_GREETER", "1")
     hl.on("hyprland.start", function()
       hl.exec_cmd('sh -c "qs -p /usr/share/quickshell/dms-greeter; hyprctl dispatch exit"')
     end)
     ```
   - Enable/start `greetd.service`.
6. **Run `./apply.sh`** from `~/my-dms`. It:
   - backs up existing user files with `.bak.<timestamp>`;
   - installs the DMS theme, wallpaper (`~/Pictures/gilded-charcoal.png`), WezTerm config + scheme, tmux config;
   - adds/ensures `SUPER + T` → `wezterm` in `~/.config/hypr/dms/binds-user.lua`;
   - merges DMS settings/session patches;
   - syncs the greeter theme/settings to `/var/cache/dms-greeter`;
   - installs `~/.local/bin/dms-local-fixes` and the systemd drop-in;
   - creates the custom greeter override with the overlap clock;
   - copies the current DMS extracted shell from `/run/user/$UID/dms-shell/*` to persistent `~/.local/share/dms-shell`, applies local fixes, then restarts DMS so it loads the persistent patched shell.
7. **Restart/reload** if needed:
   - `systemctl --user restart dms.service`
   - `hyprctl reload`
   - `tmux source-file ~/.tmux.conf` if tmux is running.
8. **Verify**:
   - `systemctl --user is-active dms.service` → active.
   - `ps -o args -C dms` shows `dms qs -p /home/<user>/.local/share/dms-shell` (persistent patched shell, not `/run` extracted path).
   - `ls -l ~/.local/bin/dms-local-fixes ~/.config/systemd/user/dms.service.d/10-local-fixes.conf`.
   - Theme JSON contains `#090a0b` for `primary` / `secondaryContainer` / `selectedContainer` and **no** `#0d0b08`.
   - Open Control Center, Dashboard (clock click), Media tab, notification popup, battery popup, lock screen, and boot greeter preview; confirm the visual rules above.
   - Greeter preview command for testing without logging out:
     `DMS_RUN_GREETER=1 DMS_GREET_CFG_DIR=/var/cache/dms-greeter qs -p /var/cache/dms-greeter/.config/quickshell/dms-greeter`

## What `apply.sh` Applies to DMS Settings

From `config/settings-patch.json`:
- `currentThemeName = custom`, `currentThemeCategory = custom`, custom theme path set by script.
- `matugenScheme = scheme-neutral`, `matugenSpec = 2021`, `matugenContrast = 0.14`.
- `widgetColorMode = default`, `widgetIconColor = custom`, `widgetIconCustomColor = #7eab6a`, `widgetActiveColor = secondary` (gold active icons).
- `widgetIconColor` is moss; active state becomes gold via `secondary`.
- `dashOptions.media.albumArtAccent = false`, `dashOptions.media.albumArtBackdrop = false` (media uses theme gold/moss instead of album-art colors).
- `focusRingColor = secondary` (gold focus rings).
- `lockScreenScrimOpacity = 60`.
- `lockScreenWidgetInstances`:
  - `lock_clock`: `desktopClock`, `style = overlap`, `twoTone = true`, `transparency = 0`, `autoPosition = true`, `colorMode = default`.
  - `lock_date`: disabled.
  - `lock_auth`: expressive, profile/password visibility always.
  - `lock_notifications`: enabled.
  - `lock_status`: media + weather enabled, background false.
  - `lock_power`: disabled (round shape config retained).
- Bar config: `spacing = 0`, `batteryColorMode = lowcharging`.
- Widgets: `workspaceSwitcher.workspaceColorMode = secondaryContainer`, unfocused `sc`, focused border disabled; `battery.batteryStyle = icon`.
- Session patch: weather `Lahore, Pakistan` (`31.5204,74.3587`), terminal override `wezterm`, wallpaper path.

## User Session / Boot Greeter Split

- Session DMS uses `config/es-gilded-charcoal.json` from `~/.config/dms/themes/`.
- Greeter cache `/var/cache/dms-greeter/settings.json` is rewritten as a regular file (not the old home symlink) with `customThemeFile` pointing to `~/.config/dms/themes/es-gilded-charcoal-greeter.json`; `colors.json` is refreshed to a readable snapshot.
- Greeter theme uses gold primary `#e8a33d`, dark on-primary `#090a0b`, moss secondary/containers, off-white text, light outline `#b8b0a1` so placeholder/help text is readable on dark wallpaper.
- `setup-greeter-clock.py` creates `/var/cache/dms-greeter/.config/quickshell/dms-greeter` as a symlink farm over `/usr/share/quickshell/dms-greeter`, with a patched `Modules/Greetd/GreeterContent.qml` (overlap gold/moss clock), custom `DMSGreeter.qml`, and `kill-system-greeter.sh` to stop the duplicate stock `/usr/share` greeter while the patched instance stays alive. It preserves old `.config` as `.config.orig` when replacing it.

## DMS Local QML Patches (`scripts/dms-local-fixes`)

The script applies to every DMS shell dir in `/run/user/$UID/dms-shell/*` and to `~/.local/share/dms-shell`; it is idempotent (checks existing text) and preserves file ownership. Summary of patches:

- **Theme / surfaces / general UI**
  - `Theme.secondaryContainer` uses raw theme color (no `Tonal.standApart` lift).
  - OSD `LevelOSD` icon/fill gold; icon background `surfaceContainerHighest`; `MicVolumeOSD` unmuted gold, muted error red; `OsdIcon` default gold; `IconOSD` default gold; Airplane/IdleInhibitor/DoNotDisturb/NumLock/Touchpad OSD active gold, inactive soft white; OSD slider defaults fill gold, track charcoal, text white.
  - `DSlider` default fill `Style.secondary`, fill text `Style.primary`, track `Style.surfaceContainerHighest`, track text `Style.surfaceText`.
  - Battery icon logic only shows charging icons when actually charging (not merely `isPluggedIn`).
  - Battery/CPU/memory warning colors: battery uses `lowcharging`; Sysmon bar number/label use warning/danger theme colors when `value.level > 0`.
  - `DButton` tonal background `surfaceContainerHighest`, text/outlined non-danger uses gold `Style.secondary`; disabled filled buttons use charcoal background and soft-white icons (`DIconButton` / `DActionButton`).
  - `DTone` non-tinted card accent = gold `Style.secondary` with dark on-accent `Style.primary`.
  - `SettingsSectionLabel` text soft white `Style.surfaceVariantText` (fixes “Available networks” and other section headers).
  - `Toast` default link color gold; notification cards/actions: action text gold, critical rail error red, DMS icon/link gold; notification center clear button error red with dark text; footer shortcut buttons charcoal/gold; notification popup timeout/progress gold.
- **Lock screen**
  - `LockAuthWidget`: accent gold; focus border accent; placeholder/hint text soft white; selected password dots dark on gold selection; keyboard/morph selected colors adjusted.
  - `LockStatusRow` battery charging/plugged color gold; `LockPowerWidget` power icon gold; `LockScreenContent` primary mode maps to gold; `LockPowerMenu` selected border gold.
  - `DesktopClockWidget`: lock accent defaults gold; `DClockWidget`: `minutesColor` uses accent on lock screen; overlap face gold, overlap shadow moss; default lock clock style `overlap`.
- **Media**
  - `MediaAccentService` secondary on-accent fallback gold; `MediaPlayerTab` fallback accent gold; `MediaOverviewCard` accent fallback gold.
  - `MediaTransport` / `MaterialTransport`: play = gold fill with dark icon; previous/next = moss fill with dark icon; disabled filled controls = charcoal fill with soft-white icon.
  - Bar `Media.qml`: play button gold fill + dark icon; placeholder play button gold/dark; nav icons moss when enabled, soft white disabled; visualizer bars gold (`AudioVisualization.barColor = Theme.secondary`); idle music-note fallback gold.
- **Navigation / launcher / overview**
  - `DNavigationBar`: selected tab icon + label gold; selected background highlight removed (transparent).
  - `DTabStrip`: selected content gold; selected highlight removed.
  - Launcher/app search: charcoal surfaces; off-white text; search/focus/icon accents gold; section icons/chevrons/check states gold; selected ring gold; swatches include moss/gold.
  - Dashboard overview: calendar/weather/wallpaper/weekly-chart accents gold; dark non-tinted card wrong-primary fixes; media overview accent gold.
- **Screenshot / markup**
  - `ScreenshotDetail` keep-open icon gold on `#090a0b`; crop overlay border gold; annotation handles gold with dark border; markup toolbar swatches gold/moss and selected ring gold; MarkupOverlay selection border/icon accents gold; clipboard preview fallback icon gold.
- **Control Center / Wi-Fi / battery popup**
  - `CcMetrics` bare active icon gold; `NetworkDetail` active Wi-Fi/cellular/adapter icons gold; Wi-Fi QR colorization gold; network tile/bare icons gold.
  - Battery popup: `BatteryHero` accent uses low/charging/normal for gold/moss/red (`lowcharging`, neutral `Theme.secondary`, accent `Theme.secondary`); track charcoal `surfaceContainerHighest`; `BatteryDeviceList` accents same; `BatteryStats` icon gold; `BatteryPopoutContent` status gold; `BatteryHistoryChart` charging gold; `BatteryPowerProfile`: selected cookie dark `#090a0b` with gold icon and gold label, unselected soft white; segment style selected dark fill + gold content.

## Known Assumptions / Manual Follow-ups

- `apply.sh` assumes DMS has already been started once and that the user can write `/var/cache/dms-greeter` (member of `greeter` group). If not, the greeter sync and custom overlap clock are skipped; fix group membership and rerun.
- `/etc/greetd/config.toml` and `/etc/greetd/dms-hypr.lua` are system files and must be created with sudo; `apply.sh` does not modify `/etc`.
- The persistent DMS shell cache (`~/.local/share/dms-shell`) is a copy of the current DMS extracted shell. After upgrading `dux-shell`/DMS, rerun `./apply.sh` (or refresh `~/.local/share/dms-shell` from the new extracted shell and run `~/.local/bin/dms-local-fixes`) so patches apply to the new version.
- Re-running `apply.sh` backs up current files with `.bak.<timestamp>`.
- Avatar/profile picture, personal user identity, and app/window-specific Hyprland configs are not reproducible from this repo; set them in DMS Settings after install.
- For hardware fan control / SSD-specific tuning mentioned in older system history (e.g. `thinkfan`, `asusctl`, `lg14fan` workarounds), those are machine-specific and are not part of the visual rice.
