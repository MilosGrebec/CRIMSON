import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../components"

FocusScope {
    id: menu
    required property var desktopState
    required property string outputName
    required property bool opened

    property string pending: ""
    property string errorText: ""
    readonly property var commands: ({
        "Log out": ["sh", "-c", 'if command -v uwsm >/dev/null && uwsm check is-active 2>/dev/null; then exec uwsm stop; fi; exec hyprctl dispatch "hl.dsp.exit()"'],
        "Restart": ["systemctl", "reboot"],
        "Shut down": ["systemctl", "poweroff"]
    })

    onOpenedChanged: if (!opened) reset()

    function reset() {
        pending = "";
        errorText = "";
    }

    function focusPage() { lockButton.forceActiveFocus(); }

    function lockScreen() {
        if (desktopState.preview || request.running)
            return;
        const config = (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config")
                     + "/hypr/crimson-lock.conf";
        Quickshell.execDetached(["sh", "-c",
                                 'if [ -r "$1" ]; then exec hyprlock --config "$1"; fi; exec hyprlock',
                                 "crimson-lock", config]);
        desktopState.panel = "";
    }

    function selectAction(action) {
        if (request.running || !Object.prototype.hasOwnProperty.call(commands, action))
            return;
        errorText = "";
        pending = action;
        cancelButton.forceActiveFocus();
    }

    function cancelAction() {
        reset();
        focusPage();
    }

    function confirmAction() {
        if (desktopState.preview || request.running || !Object.prototype.hasOwnProperty.call(commands, pending))
            return;
        errorText = "";
        request.command = commands[pending];
        request.running = true;
    }

    Keys.onEscapePressed: event => {
        if (pending !== "" && !request.running) {
            cancelAction();
            event.accepted = true;
        } else {
            event.accepted = request.running;
        }
    }

    Process {
        id: request
        stderr: StdioCollector { id: details }
        onExited: (code, status) => {
            if (code === 0 && status === 0) {
                if (menu.opened)
                    menu.desktopState.panel = "";
            } else {
                const reason = details.text.trim().split("\n")[0];
                menu.errorText = reason || "The system could not complete the request.";
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        ActionButton {
            id: lockButton
            text: "Lock screen"
            Layout.fillWidth: true
            visible: menu.pending === ""
            onClicked: menu.lockScreen()
        }
        Repeater {
            model: ["Log out", "Restart", "Shut down"]
            ActionButton {
                required property string modelData
                Layout.fillWidth: true
                visible: menu.pending === ""
                text: modelData
                onClicked: menu.selectAction(modelData)
            }
        }
        ActionButton {
            Layout.fillWidth: true
            text: "Back to Control Center"
            visible: menu.pending === ""
            onClicked: menu.desktopState.toggle("controls", menu.outputName)
        }

        Ink {
            Layout.fillWidth: true
            visible: menu.pending !== ""
            text: menu.pending + "?"
            font.pixelSize: 25
            font.weight: Font.DemiBold
        }
        Ink {
            Layout.fillWidth: true
            visible: menu.pending !== ""
            text: "Save any unsaved work before continuing."
            color: Theme.muted
            wrapMode: Text.WordWrap
        }
        RowLayout {
            Layout.fillWidth: true
            visible: menu.pending !== ""
            ActionButton {
                id: cancelButton
                Layout.fillWidth: true
                text: "Cancel"
                enabled: !request.running
                onClicked: menu.cancelAction()
            }
            ActionButton {
                Layout.fillWidth: true
                text: menu.pending
                selected: true
                enabled: !request.running
                onClicked: menu.confirmAction()
            }
        }
        Ink {
            Layout.fillWidth: true
            visible: menu.errorText !== ""
            text: menu.errorText
            color: Theme.accent
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }
        Item { Layout.fillHeight: true }
    }
}
