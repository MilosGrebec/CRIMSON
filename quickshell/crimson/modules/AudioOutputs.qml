import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../components"

ColumnLayout {
    id: outputList
    property var outputs: []
    property string current: ""
    required property var routing
    property string scanError: ""
    readonly property string error: routing.error || scanError
    readonly property bool switching: routing.running
    spacing: 5

    function refresh() {
        if (!scan.running && !routing.running)
            scan.running = true;
    }

    Component.onCompleted: refresh()

    Timer {
        id: debounce
        interval: 140
        onTriggered: outputList.refresh()
    }

    Process {
        running: outputList.visible
        command: ["env", "LC_ALL=C", "pactl", "subscribe"]
        stdout: SplitParser {
            onRead: line => {
                if (/^Event '(?:new|change|remove)' on (?:sink|card|server)(?:\s|$)/.test(line))
                    debounce.restart();
            }
        }
    }

    Process {
        id: scan
        command: ["python3", Quickshell.shellPath("bin/control-audio.py"), "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim())
                    return;
                try {
                    const state = JSON.parse(text);
                    outputList.outputs = state.outputs;
                    outputList.current = state.default;
                    outputList.scanError = "";
                } catch (error) {
                    outputList.scanError = "Could not read audio outputs.";
                }
            }
        }
        onExited: code => {
            if (code !== 0 && outputList.outputs.length === 0 && !outputList.error)
                outputList.scanError = "Audio outputs unavailable.";
        }
    }

    Connections {
        target: outputList.routing
        function onFinished() { debounce.restart(); }
    }

    Repeater {
        model: outputList.outputs
        TileButton {
            id: route
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: 32
            hint: modelData.label + (modelData.detail ? " · " + modelData.detail : "")
            selected: modelData.name === outputList.current
            enabled: !outputList.switching
            contentItem: RowLayout {
                spacing: 8
                Rectangle {
                    Layout.leftMargin: 5
                    Layout.preferredWidth: 6
                    Layout.preferredHeight: 6
                    radius: 3
                    color: route.selected ? Theme.accent : Theme.line
                }
                Ink {
                    Layout.fillWidth: true
                    text: route.modelData.label
                    elide: Text.ElideRight
                    font.pixelSize: 13
                    color: route.selected ? Theme.ink : Theme.muted
                }
                Caption {
                    Layout.rightMargin: 5
                    text: route.modelData.detail
                    font.letterSpacing: 0
                }
            }
            onClicked: outputList.routing.select(modelData.name)
        }
    }

    Ink {
        Layout.fillWidth: true
        visible: text.length > 0
        text: outputList.switching ? "Switching output…" : outputList.error
        color: outputList.error ? Theme.accent : Theme.muted
        wrapMode: Text.Wrap
        font.pixelSize: 12
    }
}
