-- Pull in the wezterm API
local wezterm = require("wezterm")

local config = {}
config.window_close_confirmation = "AlwaysPrompt"

if wezterm.config_builder then
  config = wezterm.config_builder()
end

config.color_scheme = "Catppuccin Mocha"
config.font = wezterm.font("0xProto Nerd Font", {
  weight = "Medium",
})
config.font_size = 14
config.line_height = 1

config.window_background_opacity = 0.6
config.text_background_opacity = 0.4

config.window_padding = { left = 8, bottom = 0, top = 8, right = 0 }

-- config.macos_window_background_blur = 10
config.native_macos_fullscreen_mode = false
config.macos_fullscreen_extend_behind_notch = false

-- setup toggle of top bar
config.enable_tab_bar = false

-- allow international keyboard input
config.send_composed_key_when_left_alt_is_pressed = true
config.send_composed_key_when_right_alt_is_pressed = true

-- Disable middle-click paste (primary selection)
config.mouse_bindings = {
  { event = { Down = { streak = 1, button = "Middle" } }, mods = "NONE", action = wezterm.action.Nop },
  { event = { Up = { streak = 1, button = "Middle" } }, mods = "NONE", action = wezterm.action.Nop },
}

-- Key maps
local is_mac = wezterm.target_triple:find("darwin") ~= nil

if is_mac then
  config.keys = {
    {
      key = "f",
      mods = "SHIFT|CMD",
      action = wezterm.action.ToggleFullScreen,
    },
    {
      key = "w",
      mods = "CMD",
      action = wezterm.action.DisableDefaultAssignment,
    },
    {
      key = "t",
      mods = "CMD",
      action = wezterm.action.DisableDefaultAssignment,
    },
  }
else
  -- Linux: same idea with the default CTRL|SHIFT bindings (tabs are handled by tmux).
  -- Fullscreen stays on WezTerm's default ALT+Enter (CTRL|SHIFT+F is search here).
  config.keys = {
    {
      key = "w",
      mods = "CTRL|SHIFT",
      action = wezterm.action.DisableDefaultAssignment,
    },
    {
      key = "t",
      mods = "CTRL|SHIFT",
      action = wezterm.action.DisableDefaultAssignment,
    },
  }
end

return config
