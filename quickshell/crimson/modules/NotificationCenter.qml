import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."
import "../components"

FocusScope {
    id: notifications
    required property var desktopState
    function focusPage() { quiet.forceActiveFocus(); }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10
        RowLayout {
            Layout.fillWidth: true
            ActionButton {
                id: quiet
                glyph: "bell"
                text: notifications.desktopState.dnd ? "DND on" : "DND"
                selected: notifications.desktopState.dnd
                onClicked: notifications.desktopState.dnd = !notifications.desktopState.dnd
            }
            Item { Layout.fillWidth: true }
            ActionButton {
                text: "Clear all"
                enabled: notifications.desktopState.inbox.entries.length > 0
                onClicked: notifications.desktopState.inbox.clear()
            }
        }
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: notifications.desktopState.inbox.entries
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: NotificationTile {
                required property var modelData
                width: ListView.view.width - 10
                entry: modelData
            }
            Ink {
                anchors.centerIn: parent
                visible: notifications.desktopState.inbox.entries.length === 0
                text: notifications.desktopState.preview ? "Preview leaves notifications with Mako." : "No notifications"
                color: Theme.muted
            }
        }
    }
}
