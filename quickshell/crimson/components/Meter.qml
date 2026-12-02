import QtQuick
import QtQuick.Layouts
import ".."

ColumnLayout {
    id: meter
    property string label
    property string valueText
    property real fraction: 0
    spacing: 6

    RowLayout {
        Layout.fillWidth: true
        Caption { text: meter.label }
        Item { Layout.fillWidth: true }
        Ink { text: meter.valueText; font.family: Theme.mono; font.pixelSize: 11 }
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 3
        radius: 1.5
        color: Theme.line
        Rectangle {
            height: parent.height
            width: parent.width * Math.max(0, Math.min(1, meter.fraction))
            radius: 1.5
            color: Theme.accent
            Behavior on width { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
        }
    }
}
