-- CRIMSON integration for Hyprland's Lua configuration.
local env_config = os.getenv("XDG_CONFIG_HOME")
local config_home = env_config and env_config ~= "" and env_config or (os.getenv("HOME") .. "/.config")

local function shell_quote(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end

local shell = shell_quote(config_home .. "/quickshell/crimson")
local session = shell_quote(config_home .. "/quickshell/crimson/bin/session")
local qs = "quickshell ipc --path " .. shell .. " call crimson "

hl.on("hyprland.start", function()
    hl.exec_cmd(session)
end)

hl.bind("SUPER + space", hl.dsp.exec_cmd(qs .. "launcher || rofi -show drun || hyprlauncher"), { description = "Open application launcher" })
hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd(qs .. "controls"), { description = "Open Control Center" })
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd(qs .. "notifications"), { description = "Open notifications" })
hl.bind("SUPER + SHIFT + F12", hl.dsp.exec_cmd(qs .. "gaming"), { description = "Toggle Gaming Mode" })

-- CRIMSON Atmosphere
hl.bind("SUPER + ALT + L", hl.dsp.exec_cmd("hyprlock --config " .. shell_quote(config_home .. "/hypr/crimson-lock.conf")))

-- CRIMSON tools
hl.bind("SUPER + TAB", hl.dsp.exec_cmd(qs .. "overview"), { description = "Open window overview" })
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd(qs .. "clipboard"), { description = "Open clipboard history" })

hl.bind("SUPER + F1", hl.dsp.exec_cmd(qs .. "shortcuts"), { description = "Show keyboard shortcuts" })
