import QtQuick
import Quickshell
import Quickshell.Hyprland
import "."

Scope {
    id: displayShell
    required property var output
    required property var desktopState
    readonly property var monitor: Hyprland.monitorFor(output)
    readonly property bool primary: desktopState.primary === output.name
    readonly property bool fullscreen: desktopState.fullscreenState.outputs.includes(output.name)
    readonly property bool chrome: !desktopState.gaming && !fullscreen

    DesktopWidgets {
        output: displayShell.output
        desktopState: displayShell.desktopState
        showWidgets: displayShell.primary && !displayShell.desktopState.gaming
    }
    Sidebar {
        output: displayShell.output
        monitor: displayShell.monitor
        desktopState: displayShell.desktopState
        visible: displayShell.chrome
    }
    Dock {
        output: displayShell.output
        desktopState: displayShell.desktopState
        visible: displayShell.primary && displayShell.chrome && !displayShell.desktopState.panel
    }
    Drawer {
        output: displayShell.output
        desktopState: displayShell.desktopState
    }
    AudioOsd {
        output: displayShell.output
        media: displayShell.desktopState.media
        allowed: displayShell.primary && !displayShell.desktopState.gaming
    }
    Toast {
        output: displayShell.output
        desktopState: displayShell.desktopState
        allowed: displayShell.chrome && !displayShell.desktopState.panel
                 && (Hyprland.focusedMonitor?.name ?? displayShell.desktopState.primary) === displayShell.output.name
    }
}
