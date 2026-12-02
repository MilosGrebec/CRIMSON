import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: toast
    required property var output
    required property var desktopState
    required property bool allowed
    readonly property var entry: allowed ? desktopState.inbox.toast : null

    onEntryChanged: { if (entry) slide?.restart(); }

    screen: output
    anchors { top: true; right: true }
    margins { right: 17; top: 17 }
    implicitWidth: Math.min(372, output.width - 30)
    implicitHeight: card.implicitHeight
    visible: entry !== null
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "crimson-toast"

    NotificationTile {
        id: card
        anchors.fill: parent
        entry: toast.entry
        compact: true
        transform: Translate { id: offset }
    }

    ParallelAnimation {
        id: slide
        NumberAnimation {
            target: offset
            property: "x"
            from: 11
            to: 0
            duration: Theme.motion
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: card
            property: "opacity"
            from: 0.55
            to: 1
            duration: Theme.fast
        }
    }
}
