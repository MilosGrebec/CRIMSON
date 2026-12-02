import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import ".."
import "../components"

Item {
    id: tile
    required property var entry
    property bool compact: false
    property bool canDismiss: true
    readonly property bool critical: entry?.urgency === NotificationUrgency.Critical
    readonly property color accent: critical ? Theme.accent : "#7ae2ef"
    readonly property var shownActions: {
        const actions = Array.from(entry?.actions ?? []);
        return compact ? actions.slice(0, 2) : actions;
    }
    readonly property string iconName: entry?.appIcon
        || (entry?.desktopEntry ? DesktopEntries.heuristicLookup(entry.desktopEntry)?.icon : "") || ""
    implicitHeight: details.implicitHeight + 26

    HudPlate {
        anchors.fill: parent
        accent: tile.accent
    }

    ColumnLayout {
        id: details
        width: parent.width - 28
        x: 14
        y: 13
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                radius: 4
                color: "#111d2c"
                border.color: "#364258"
                AppIcon {
                    anchors.centerIn: parent
                    iconName: tile.iconName
                    fallback: "bell"
                    width: 22
                    height: 22
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                Caption {
                    Layout.fillWidth: true
                    text: (tile.entry?.appName || "SYSTEM").toUpperCase()
                    color: tile.accent
                    font.letterSpacing: 0.8
                    elide: Text.ElideRight
                }
                Ink {
                    Layout.fillWidth: true
                    text: tile.entry?.summary || "Notification"
                    font.weight: Font.DemiBold
                    font.pixelSize: 15
                    elide: Text.ElideRight
                }
            }

            TileButton {
                visible: tile.canDismiss
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                glyphSize: 15
                glyph: "close"
                hint: "Dismiss notification"
                onClicked: tile.entry?.dismiss()
            }
        }

        Ink {
            Layout.fillWidth: true
            visible: text.length > 0
            text: tile.entry?.body ?? ""
            color: "#b7c5d8"
            font.pixelSize: 12
            wrapMode: Text.Wrap
            maximumLineCount: tile.compact ? 2 : 5
            elide: Text.ElideRight
        }

        Flow {
            Layout.fillWidth: true
            Layout.preferredHeight: implicitHeight
            visible: tile.shownActions.length > 0
            spacing: 5

            Repeater {
                model: tile.shownActions
                TileButton {
                    id: action
                    required property var modelData
                    text: modelData.text || "Open"
                    width: Math.min(label.implicitWidth + 22, details.width)
                    height: 28
                    selected: true
                    contentItem: Ink {
                        id: label
                        text: action.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        font.pixelSize: 12
                    }
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
