# CRIMSON

A custom Wayland desktop shell for my Arch Linux workstation. Built with **Quickshell and QML**, driven by **Hyprland's Lua configuration**, and designed around a vertical sidebar and a compact desktop HUD.

![CRIMSON desktop on Arch Linux with a vertical workspace sidebar, desktop clock, system telemetry and music controls](docs/assets/desktop.png)

## Desktop

| Area | What it does |
| --- | --- |
| **Sidebar and dock** | Switch workspaces, see which apps are open, minimize and restore windows from the sidebar, and launch favorites from the auto-hide dock. |
| **Desktop HUD** | A clock, CPU and RAM telemetry, NVIDIA GPU readings, and a Now Playing card sit on the main monitor. The sidebar clock grows when there's room. |
| **Audio and media** | Switch between PipeWire audio outputs, control MPRIS players, and see a 36-band CAVA spectrum in Now Playing. Bar height follows the sound and the cyan fill shows track progress when the player reports it. |
| **Panels and shortcuts** | Application launcher, window overview, clipboard history, notification center, control center, and a searchable list of Hyprland bindings. |
| **Fullscreen and gaming** | The shell pulls back around fullscreen windows. A separate Gaming Mode hides the desktop controls and widgets. |
| **Lock and sign-in** | Hyprlock and the optional SDDM greeter share a dark HUD design, large clock, and static wallpaper. |

## Shortcuts

| Shortcut | Action |
| --- | --- |
| `Super + F1` | Open the searchable shortcut list |
| `Super + Space` | Open the application launcher |
| `Super + Tab` | Open the window overview |
| `Super + Shift + C` | Open Control Center |
| `Super + Shift + N` | Open Notification Center |
| `Super + Shift + V` | Open clipboard history |
| `PrtSc` or `Super + Shift + S` | Select a region and copy it to the clipboard |
| `Shift + PrtSc` | Copy a screenshot of all screens |
| `Super + Shift + F12` | Toggle Gaming Mode |
| `Esc` | Close the current panel |

## Layout and customization

| Path | Contains |
| --- | --- |
| [quickshell/crimson](quickshell/crimson/) | QML entry point, settings, visual theme, components, panels, services, and helper scripts |
| [hypr/crimson](hypr/crimson/) | Lua integration, startup, appearance, and shell bindings |
| [hypr/hyprland.lua](hypr/hyprland.lua) | Workstation configuration with display layout, window rules, and compositor bindings |
| [hypr](hypr/) | Hyprpaper and Hyprlock settings |
| `sddm/crimson/` | Optional Qt 6 sign-in theme when exported from the installed setup |

Start with `Settings.qml` for displays, workspaces, and launcher pins. Change `Theme.qml` for the palette and typography. My layout uses **DP-2** as the main display, **DP-1** as the second display, and **HDMI-A-2** for the TV. Any display names used by the desktop widgets also need to match your setup.

## Running on another machine

This is a snapshot of my daily Arch Linux configuration, built on **Hyprland 0.57.2 with Lua** and **Quickshell 0.3.2**. Adapting the display layout, app commands, and wallpaper paths is part of setup.

**Dependencies**

- **Shell:** Quickshell, Python, PipeWire and WirePlumber.
- **Desktop features:** CAVA for the spectrum, `cliphist` and `wl-clipboard` for clipboard history, `grim` and `slurp` for screenshots, and `pavucontrol` for the full audio mixer. GPU readings use `nvidia-smi` on my RTX 3060.
- **Appearance and session:** Inter, JetBrains Mono and Papirus icons. Hyprpaper and Hyprlock handle wallpaper and locking. Qt 6 SDDM is optional.

**First run**

1. Review `hypr/hyprland.lua` and `quickshell/crimson/Settings.qml`. Replace the display names, local paths, and any app commands that differ on your machine.
2. Back up your active configuration before merging the Lua rules and shell integration. Use the included main Lua file as a reference for the startup and keybind setup.
3. From the repository root, test the shell in your Hyprland session:

   ```bash
   CRIMSON_PREVIEW=1 quickshell --path "$PWD/quickshell/crimson"
   ```

4. When you're ready to use it as your shell, copy `quickshell/crimson/` to `${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/crimson/`, merge the relevant Lua files under `hypr/`, and sign into a new Hyprland session. Use your own image files for Hyprpaper, Hyprlock, and the optional SDDM theme. For SDDM, match the image filename referenced in its `Main.qml` and preview the theme before enabling it.

## Design and artwork

CRIMSON started as a crimson-red Hyprland theme and evolved into a cyberpunk-inspired desktop shell.

The screenshot shows my personal desktop. The wallpaper and other third-party artwork are separate from the configuration.

Cyberpunk 2077 was developed by CD Projekt Red. CRIMSON is an independent project.

Wallpaper source: [Porsche × Cyberpunk 2077 on HDQwalls](https://hdqwalls.com/porsche-x-cyberpunk-2077-wallpaper).

## References

- [Hyprland](https://hypr.land/) is the Wayland compositor.
- [Quickshell](https://quickshell.org/) is the QML framework behind the desktop shell.
- [CAVA](https://github.com/karlstav/cava) drives the live audio spectrum.
- [Cyber](https://github.com/nodegin/Cyber) and [end-4’s dotfiles](https://github.com/end-4/dots-hyprland) were visual references for the desktop design.