import QtQuick
import Quickshell
import ".."

Item {
    id: icon
    property string iconName: ""
    property string fallback: "apps"
    implicitWidth: 30
    implicitHeight: 30

    Image {
        id: image
        anchors.fill: parent
        source: icon.iconName.startsWith("/") ? "file://" + icon.iconName
              : icon.iconName ? Quickshell.iconPath(icon.iconName, true) : ""
        sourceSize.width: width * 2
        sourceSize.height: height * 2
        asynchronous: true
        fillMode: Image.PreserveAspectFit
        visible: status === Image.Ready
    }
    Glyph {
        anchors.centerIn: parent
        width: Math.min(22, parent.width)
        height: width
        name: icon.fallback
        ink: Theme.accent
        visible: !image.visible
    }
}
