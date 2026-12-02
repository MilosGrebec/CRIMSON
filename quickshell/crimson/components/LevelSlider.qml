import QtQuick
import QtQuick.Controls
import ".."

Slider {
    id: control
    from: 0
    to: 1
    stepSize: 0.02
    implicitHeight: 30
    hoverEnabled: true

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + control.availableHeight / 2 - height / 2
        width: control.availableWidth
        height: 4
        radius: 2
        color: Theme.line
        Rectangle { width: control.visualPosition * parent.width; height: parent.height; radius: 2; color: Theme.accent }
    }
    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight / 2 - height / 2
        implicitWidth: 13
        implicitHeight: 13
        radius: 7
        color: control.pressed || control.visualFocus ? Theme.ink : Theme.accent
        border.color: Theme.ink
        border.width: control.visualFocus ? 2 : 0
    }
}
