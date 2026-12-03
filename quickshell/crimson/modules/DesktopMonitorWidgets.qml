import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import ".."
import "../components"

ColumnLayout {
    id: stack
    required property var desktopState
    required property string outputName
    readonly property alias playerCard: music
    readonly property alias statsCard: system
    spacing: 12

    Item {
        id: system
        Layout.fillWidth: true
        implicitHeight: 137

        Shape {
            id: frame
            anchors.fill: parent
            ShapePath {
                fillColor: "#f00a101c"
                strokeColor: "#46546c"
                strokeWidth: 1
                startX: 0.5
                startY: 0.5
                PathLine { x: frame.width - 18; y: 0.5 }
                PathLine { x: frame.width - 0.5; y: 18 }
                PathLine { x: frame.width - 0.5; y: frame.height - 0.5 }
                PathLine { x: 0.5; y: frame.height - 0.5 }
                PathLine { x: 0.5; y: 0.5 }
            }
        }

        Rectangle {
            x: 16
            width: 34
            height: 2
            color: Theme.accent
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 13
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                Layout.rightMargin: 7
                Caption { text: "SYSTEM"; color: "#c3d4e9" }
                Item { Layout.fillWidth: true }
                Caption {
                    text: stack.desktopState.stats.temperature >= 0
                          ? "GPU " + stack.desktopState.stats.temperature + "°C" : ""
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: "#364258"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: [
                        { label: "CPU", panel: "cpu", field: "cpu" },
                        { label: "RAM", panel: "ram", field: "memory" },
                        { label: "GPU", panel: "gpu", field: "gpu" }
                    ]
                    MonitorMetric {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 84
                        padding: 7
                        label: modelData.label
                        value: stack.desktopState.stats[modelData.field]
                        onClicked: stack.desktopState.toggle(modelData.panel, stack.outputName)
                    }
                }
            }
        }
    }

    MusicCard {
        id: music
        Layout.fillWidth: true
        media: stack.desktopState.media
        expanded: true
        visualize: true
        visible: !!player
    }
}
