import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."

Item {
    id: spectrum
    required property bool playing
    required property real progress
    readonly property int barCount: 36
    readonly property real cursorWidth: Math.max(0, Math.min(1, progress)) * width
    property var levels: []

    function consume(line) {
        const values = line.trim().replace(/;$/, "").split(";");
        if (values.length !== barCount)
            return;
        const frame = values.map(Number);
        if (frame.some(value => !Number.isFinite(value)))
            return;
        levels = frame.map(value => Math.max(0, Math.min(1, value / 100)));
    }

    Process {
        command: ["cava", "-p", Quickshell.shellPath("crimson-spectrum.conf")]
        running: spectrum.visible && spectrum.playing
        stdout: SplitParser { onRead: line => spectrum.consume(line) }
        onExited: spectrum.levels = []
    }

    onPlayingChanged: if (!playing) levels = []
    onVisibleChanged: if (!visible) levels = []

    RowLayout {
        anchors.fill: parent
        spacing: 3

        Repeater {
            model: spectrum.barCount
            delegate: Item {
                id: lane
                required property int index
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                readonly property real level: spectrum.playing ? (spectrum.levels[index] || 0) : 0

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.round(3 + lane.level * (parent.height - 3))
                    color: "#26384d"

                    Behavior on height {
                        NumberAnimation {
                            duration: 75
                            easing.type: Easing.OutQuad
                        }
                    }
                    Rectangle {
                        width: Math.max(0, Math.min(parent.width, spectrum.cursorWidth - lane.x))
                        height: parent.height
                        color: "#7ae2ef"
                    }
                }
            }
        }
    }
}
