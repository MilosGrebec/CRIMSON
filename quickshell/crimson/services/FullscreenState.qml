import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Scope {
    id: state
    property var outputs: []
    readonly property bool any: outputs.length > 0
    property bool pending: false

    function refresh() {
        if (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE"))
            debounce.restart();
    }

    Component.onCompleted: refresh()

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (/^(fullscreen|workspace|focusedmon|monitoradded|monitorremoved|activespecial|movewindow|closewindow|openwindow|configreloaded)/.test(event.name))
                state.refresh();
        }
    }

    Timer {
        id: debounce
        interval: 45
        onTriggered: {
            if (query.running)
                state.pending = true;
            else
                query.running = true;
        }
    }

    Process {
        id: query
        command: ["hyprctl", "repl", `
            local outputs = {}
            for _, monitor in ipairs(hl.get_monitors()) do
                local workspace = monitor.active_workspace
                local special = monitor.active_special_workspace
                if (workspace and workspace.fullscreen_mode == 2) or
                   (special and special.fullscreen_mode == 2) then
                    table.insert(outputs, monitor.name)
                end
            end
            return "CRIMSON:" .. table.concat(outputs, ",")
        `]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim();
                if (line.startsWith("CRIMSON:")) {
                    const names = line.slice(8);
                    state.outputs = names ? names.split(",") : [];
                }
            }
        }
        onExited: (code, status) => {
            if (state.pending) {
                state.pending = false;
                state.refresh();
            }
        }
    }
}
