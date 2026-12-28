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
local is_windows = wezterm.target_triple:find("windows") ~= nil

if is_windows then
  -- Windows has no native tmux, so WezTerm's own tabs/panes stand in for it,
  -- with the same CTRL+Space prefix and keys as tmux/tmux-keybindings.conf.
  local act = wezterm.action
  config.default_prog = { "pwsh.exe", "-NoLogo" }
  config.win32_system_backdrop = "Acrylic"

  config.enable_tab_bar = true
  config.use_fancy_tab_bar = false
  config.hide_tab_bar_if_only_one_tab = true

  config.leader = { key = "Space", mods = "CTRL", timeout_milliseconds = 1000 }
  config.keys = {
    { key = "Space", mods = "LEADER|CTRL", action = act.SendKey({ key = "Space", mods = "CTRL" }) },
    { key = "r", mods = "LEADER", action = act.ReloadConfiguration },
    { key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
    { key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },
    { key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
    { key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
    { key = "c", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
    { key = "|", mods = "LEADER|SHIFT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    { key = "-", mods = "LEADER", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
    { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
    { key = "x", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
    { key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },
    { key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) },
    { key = "[", mods = "LEADER", action = act.ActivateCopyMode },
    -- same as the Linux branch below: tabs are handled via the leader
    { key = "w", mods = "CTRL|SHIFT", action = act.DisableDefaultAssignment },
    { key = "t", mods = "CTRL|SHIFT", action = act.DisableDefaultAssignment },
  }
  -- tmux windows start at 1 (base-index 1)
  for i = 1, 9 do
    table.insert(config.keys, { key = tostring(i), mods = "LEADER", action = act.ActivateTab(i - 1) })
  end
elseif is_mac then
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
