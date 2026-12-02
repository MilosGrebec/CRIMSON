//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell
import Quickshell.Io
import "services"
import "modules"

ShellRoot {
    Desktop { id: desktop }

    WorkshopWallpaper {
        enabled: false
        gaming: desktop.gaming
        fullscreen: desktop.fullscreenState.any
    }

    Variants {
        model: Quickshell.screens
        ScreenShell {
            required property var modelData
            output: modelData
            desktopState: desktop
        }
    }

    IpcHandler {
        target: "crimson"
        function shortcuts(): void { desktop.toggle("shortcuts"); }
        function ping(): string { return desktop.preview ? "CRIMSON preview ready" : "CRIMSON ready"; }
        function launcher(): void { desktop.toggle("launcher"); }
        function overview(): void { desktop.toggle("overview"); }
        function clipboard(): void { desktop.toggle("clipboard"); }
        function gpu(): void { desktop.toggle("gpu"); }
        function controls(): void { desktop.toggle("controls"); }
        function notifications(): void { desktop.toggle("notifications"); }
        function gaming(): void { desktop.toggleGaming(); }
        function status(): string {
            return JSON.stringify({ gaming: desktop.gaming, panel: desktop.panel,
                screens: Quickshell.screens.map(screen => screen.name), preview: desktop.preview });
        }
    }
}
