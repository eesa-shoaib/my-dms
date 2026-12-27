local wezterm = require 'wezterm'
local act = wezterm.action
local config = {}

if wezterm.config_builder then
  config = wezterm.config_builder()
end

-- Urdu & Bidirectional Text Support
config.bidi_enabled = true
config.bidi_direction = 'AutoLeftToRight'

-- Fonts & Size
config.font = wezterm.font_with_fallback({
  'JetBrains Mono',
  'Noto Sans Arabic',
})
config.font_size = 14.0
config.line_height = 1.15

config.color_scheme = 'es-gilded-charcoal'

-- Minimal UI & Padding
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.window_padding = {
  left = 10,
  right = 10,
  top = 10,
  bottom = 10,
}

config.default_cursor_style = 'SteadyBlock'
config.scrollback_lines = 10000

-- Lower scroll speed on stable builds (1 line per wheel event instead of 3)
config.alternate_buffer_wheel_scroll_speed = 1
config.mouse_bindings = {
  {
    event = { Down = { streak = 1, button = { WheelUp = 1 } } },
    mods = 'NONE',
    alt_screen = false,
    action = act.ScrollByLine(-1),
  },
  {
    event = { Down = { streak = 1, button = { WheelDown = 1 } } },
    mods = 'NONE',
    alt_screen = false,
    action = act.ScrollByLine(1),
  },
}

return config
