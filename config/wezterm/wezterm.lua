local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.color_scheme = "es-gilded-charcoal"
config.font = wezterm.font("Share Tech Mono")
config.font_size = 16.0

config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

config.window_decorations = "NONE"
config.window_padding = { left = 12, right = 12, top = 12, bottom = 12 }
config.window_background_opacity = 1.0
config.scrollback_lines = 3023
config.enable_scroll_bar = false

config.default_cursor_style = "BlinkingBlock"
config.cursor_blink_rate = 500
config.audible_bell = "Disabled"

return config
