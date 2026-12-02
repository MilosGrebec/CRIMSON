import QtQuick
import QtQuick.Controls
import ".."

AbstractButton {
    id: control
    property string glyph: ""
    property string hint: text
    property bool selected: false
    property int glyphSize: 20
    implicitWidth: 42
    implicitHeight: 42
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: hint

    background: Rectangle {
        radius: 9
        color: control.down ? Theme.crimson
              : control.selected ? Theme.selected
              : control.hovered || control.visualFocus ? Theme.raised : "transparent"
        border.width: control.selected || control.visualFocus ? 1 : 0
        border.color: control.visualFocus ? Theme.accent : Theme.crimson
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }

    contentItem: Item {
        Glyph {
            anchors.centerIn: parent
            width: control.glyphSize
            height: width
            visible: control.glyph.length > 0
            name: control.glyph
            ink: control.selected ? Theme.accent : Theme.ink
        }
        Ink {
            anchors.centerIn: parent
            visible: control.glyph.length === 0
            text: control.text
            font.family: Theme.mono
            font.pixelSize: 12
            color: control.selected ? Theme.accent : Theme.muted
        }
    }

    ToolTip.visible: hovered && hint.length > 0
    ToolTip.delay: 600
    ToolTip.text: hint
}
