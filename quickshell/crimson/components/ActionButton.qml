import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."

AbstractButton {
    id: control
    property string glyph: ""
    property bool selected: false
    hoverEnabled: true
    implicitHeight: 39
    implicitWidth: body.implicitWidth + 28

    background: Rectangle {
        radius: 8
        color: control.down ? Theme.crimson : control.selected ? Theme.selected
              : control.hovered ? Theme.raised : Theme.background
        border.color: control.selected || control.visualFocus ? Theme.crimson : Theme.line
        border.width: 1
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }

    contentItem: Item {
        opacity: control.enabled ? 1 : 0.43
        RowLayout {
            id: body
            anchors.centerIn: parent
            spacing: 7
            Glyph { visible: control.glyph !== ""; name: control.glyph; Layout.preferredWidth: 16; Layout.preferredHeight: 16 }
            Ink { text: control.text; font.pixelSize: 12 }
        }
    }
}
