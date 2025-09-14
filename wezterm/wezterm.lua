local wezterm = require("wezterm")
local config = {}

if wezterm.config_builder then
    config = wezterm.config_builder()
end

-- === Rosé Pine Theme (plugin) ===
-- variants: .main, .moon, .dawn
local theme = wezterm.plugin.require("https://github.com/neapsix/wezterm").main
config.default_cursor_style = "BlinkingBar"
config.cursor_blink_rate = 300

config.colors = theme.colors()
config.window_frame = theme.window_frame() -- needed only if using fancy tab bar

-- === Appearance ===
config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 16
config.front_end = "OpenGL"

-- === Window ===
config.window_decorations = "RESIZE"
config.window_background_opacity = 0.6 -- semi-transparent
config.win32_system_backdrop = "Mica" -- Windows 11 glass blur
config.macos_window_background_blur = 20 -- macOS blur effect

-- === Default Shell ===
config.default_prog = { "pwsh.exe" }

-- === Tab Bar ===
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = false
config.tab_and_split_indices_are_zero_based = true
config.enable_kitty_keyboard = false

-- === Leader Key ===
config.leader = { key = "q", mods = "ALT", timeout_milliseconds = 2000 }

-- === Keybindings ===
config.keys = {
    { mods = "LEADER", key = "c", action = wezterm.action.SpawnTab("CurrentPaneDomain") },
    { mods = "LEADER", key = "x", action = wezterm.action.CloseCurrentPane({ confirm = true }) },
    { mods = "LEADER", key = "b", action = wezterm.action.ActivateTabRelative(-1) },
    { mods = "LEADER", key = "n", action = wezterm.action.ActivateTabRelative(1) },
    { mods = "LEADER", key = "\\", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    { mods = "LEADER", key = "-", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
    { mods = "LEADER", key = "h", action = wezterm.action.ActivatePaneDirection("Left") },
    { mods = "LEADER", key = "j", action = wezterm.action.ActivatePaneDirection("Up") },
    { mods = "LEADER", key = "k", action = wezterm.action.ActivatePaneDirection("Down") },
    { mods = "LEADER", key = "l", action = wezterm.action.ActivatePaneDirection("Right") },
    { mods = "LEADER", key = "LeftArrow", action = wezterm.action.AdjustPaneSize({ "Left", 5 }) },
    { mods = "LEADER", key = "RightArrow", action = wezterm.action.AdjustPaneSize({ "Right", 5 }) },
    { mods = "LEADER", key = "DownArrow", action = wezterm.action.AdjustPaneSize({ "Down", 5 }) },
    { mods = "LEADER", key = "UpArrow", action = wezterm.action.AdjustPaneSize({ "Up", 5 }) },

    -- Override default split shortcuts to inherit current shell
    { key = "-", mods = "ALT|SHIFT", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
    { key = "|", mods = "ALT|SHIFT", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },

    -- New tab inherits current shell (CTRL+SHIFT+T)
    { key = "T", mods = "CTRL|SHIFT", action = wezterm.action.SpawnTab("CurrentPaneDomain") },
}

-- Activate tabs 0–9
for i = 0, 9 do
    table.insert(config.keys, {
        key = tostring(i),
        mods = "LEADER",
        action = wezterm.action.ActivateTab(i),
    })
end

-- === Status Line with 🌊 indicator ===
wezterm.on("update-right-status", function(window, _)
    local prefix = ""
    local arrow_fg = { Foreground = { Color = "#c6a0f6" } }
    local STAR = utf8.char(0x2726) -- ✦
    local SOLID_LEFT_ARROW = ""

    if window:leader_is_active() then
        prefix = " " .. STAR
        SOLID_LEFT_ARROW = utf8.char(0xe0b2)
    end
    if window:active_tab():tab_id() ~= 0 then
        arrow_fg = { Foreground = { Color = "#1e2030" } }
    end

    window:set_left_status(wezterm.format({
        { Background = { Color = "FF1D256B" } },
        { Text = prefix },
        arrow_fg,
        { Text = SOLID_LEFT_ARROW },
    }))
end)

-- === Window Centering & Sizing on Startup ===
wezterm.on("gui-startup", function(cmd)
    local screen = wezterm.gui.screens().active
    local tab, pane, window = wezterm.mux.spawn_window(cmd or {})
    local gui_window = window:gui_window()
    gui_window:set_inner_size(1102, 832)
    wezterm.sleep_ms(50)
    local dims = gui_window:get_dimensions()
    gui_window:set_position(
        math.floor((screen.width - dims.pixel_width) / 2),
        math.floor((screen.height - dims.pixel_height) / 2)
    )
end)

return config
