import QtQuick
import QtQuick.Shapes
import Quickshell.Hyprland
import ".."
import "../components"

Item {
    id: clock
    required property var output
    required property date date
    readonly property var monitor: Hyprland.monitorFor(output)
    readonly property var workspace: monitor?.activeWorkspace
    readonly property string workspaceLabel: workspace
        ? (workspace.id > 0 ? String(workspace.id).padStart(2, "0") : workspace.name) : ""
    readonly property color plate: "#f00a101c"

    implicitWidth: 264
    implicitHeight: 126

    Shape {
        id: frame
        anchors.fill: parent
        ShapePath {
            fillColor: clock.plate
            strokeWidth: 1
            strokeColor: "#46546c"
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
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.top: parent.top
        width: 34
        height: 2
        color: Theme.accent
    }

    Rectangle {
        anchors.top: parent.top
        anchors.topMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 19
        visible: clock.workspaceLabel.length > 0
        width: Math.min(96, workspaceText.implicitWidth + 14)
        height: 20
        radius: 2
        color: "#341822"
        border.color: "#77313e"

        Caption {
            id: workspaceText
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.letterSpacing: 0.35
            text: clock.workspaceLabel ? "WS " + clock.workspaceLabel : ""
            color: "#ff9ca3"
        }
    }

    Ink {
        id: time
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.bottom: divider.top
        anchors.bottomMargin: 2
        text: Qt.formatTime(clock.date, "HH:mm")
        font.family: Theme.mono
        font.weight: Font.DemiBold
        font.pixelSize: Math.min(52, Math.floor((clock.width - 30) / 3.2))
        font.letterSpacing: -3
    }

    Rectangle {
        id: divider
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 16
        anchors.bottom: footer.top
        anchors.bottomMargin: 6
        height: 1
        color: "#364258"
    }

    Caption {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 17
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: clock.date.toLocaleDateString(Qt.locale("sr_Latn_RS"), "dddd · dd. MMMM").toUpperCase()
        color: "#c3d4e9"
        font.letterSpacing: 0.8
        elide: Text.ElideRight
    }
}
