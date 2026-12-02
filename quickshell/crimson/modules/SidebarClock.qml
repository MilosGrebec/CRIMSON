import QtQuick
import QtQuick.Shapes
import ".."
import "../components"

Item {
    id: clock
    required property date date
    required property real edgeInset
    required property real availableHeight
    implicitHeight: Math.max(61, Math.min(148, Math.round(availableHeight * 0.46)))
    height: Math.min(availableHeight, implicitHeight)
    readonly property real scaleAmount: Math.max(0, (height - 61) / 87)
    readonly property int digitSize: Math.round(15 + 8 * scaleAmount)

    Rectangle {
        objectName: "sidebarClockAccent"
        x: 1 - clock.edgeInset
        anchors.verticalCenter: parent.verticalCenter
        width: 2
        height: Math.round(28 + 28 * clock.scaleAmount)
        radius: 1
        color: Theme.accent
    }

    Shape {
        id: face
        anchors.centerIn: parent
        width: Math.min(37, parent.width)
        height: parent.height
        readonly property int corner: 8

        ShapePath {
            strokeColor: Theme.line
            strokeWidth: 1
            fillColor: Theme.surface
            startX: 0.5
            startY: 0.5
            PathLine { x: face.width - face.corner; y: 0.5 }
            PathLine { x: face.width - 0.5; y: face.corner }
            PathLine { x: face.width - 0.5; y: face.height - 0.5 }
            PathLine { x: face.corner; y: face.height - 0.5 }
            PathLine { x: 0.5; y: face.height - face.corner }
            PathLine { x: 0.5; y: 0.5 }
        }
        ShapePath {
            strokeColor: Theme.crimson
            strokeWidth: 1
            fillColor: "transparent"
            startX: face.width - face.corner - 9
            startY: 0.5
            PathLine { x: face.width - face.corner; y: 0.5 }
            PathLine { x: face.width - 0.5; y: face.corner }
            PathLine { x: face.width - 0.5; y: face.corner + 9 }
        }

        Column {
            anchors.centerIn: parent
            spacing: Math.round(3 + 6 * clock.scaleAmount)

            Ink {
                objectName: "sidebarHour"
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(clock.date, "HH")
                font.family: Theme.mono
                font.pixelSize: clock.digitSize
                font.weight: Font.DemiBold
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.round(12 + 7 * clock.scaleAmount)
                height: 1
                color: Theme.line
                Rectangle {
                    width: 5
                    height: parent.height
                    color: Theme.crimson
                }
            }
            Ink {
                objectName: "sidebarMinute"
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(clock.date, "mm")
                font.family: Theme.mono
                font.pixelSize: clock.digitSize
                font.weight: Font.DemiBold
                color: Theme.accent
            }
        }
    }
}
