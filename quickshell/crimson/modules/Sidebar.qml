import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import ".."
import "../components"

PanelWindow {
    id: rail
    required property var output
    required property var monitor
    required property var desktopState
    screen: output
    color: "transparent"
    anchors { left: true; top: true; bottom: true }
    implicitWidth: Settings.compactOutputs.includes(output.name) ? Theme.rail - 6 : Theme.rail
    margins { top: 13; bottom: 13 }
    exclusiveZone: desktopState.preview ? 0 : implicitWidth
    WlrLayershell.namespace: "crimson-sidebar"
    mask: Region { item: body; radius: Theme.radius }

    Card {
        id: body
        x: 8
        width: parent.width - 13
        height: parent.height
        color: Theme.background

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 7

            TileButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 5
                contentItem: SamuraiMark {}
                hint: "Applications · Super + Space"
                selected: true
                onClicked: rail.desktopState.toggle("launcher", rail.output.name)
            }
            Rectangle { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 24; Layout.preferredHeight: 1; color: Theme.line }
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(workspaces.contentHeight, 380, Math.max(54, body.height - 350 - minimized.shelfHeight))
                ListView {
                    id: workspaces
                    anchors.fill: parent
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    spacing: 4
                    model: {
                        const all = Hyprland.workspaces.values;
                        const local = all.filter(ws => ws.id > 0 && ws.monitor?.name === rail.output.name);
                        const ids = rail.desktopState.primary === rail.output.name
                            ? Settings.workspaceIds.filter(id => !all.some(ws => ws.id === id && ws.monitor?.name !== rail.output.name))
                            : [];
                        return Array.from(new Set(ids.concat(local.map(ws => ws.id)))).sort((a, b) => a - b);
                    }
                    delegate: Item {
                        id: workspaceRow
                        required property int modelData
                        width: workspaces.width
                        height: workspaceButton.height

                        TileButton {
                            id: workspaceButton
                            readonly property var workspace: Hyprland.workspaces.values.find(ws => ws.id === workspaceRow.modelData) ?? null
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 38
                            height: apps.length ? 38 : 24
                            readonly property var apps: rail.desktopState.workspaceApps(workspace)
                            text: String(workspaceRow.modelData).padStart(2, "0")
                            hint: "Workspace " + workspaceRow.modelData
                            selected: rail.monitor?.activeWorkspace?.id === workspaceRow.modelData || (workspace?.urgent ?? false)
                            opacity: workspace || selected ? 1 : 0.66
                            contentItem: ColumnLayout {
                                spacing: 1
                                Ink {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: workspaceButton.text
                                    font.family: Theme.mono
                                    font.pixelSize: 12
                                    color: workspaceButton.selected ? Theme.accent : Theme.muted
                                }
                                RowLayout {
                                    Layout.alignment: Qt.AlignHCenter
                                    visible: workspaceButton.apps.length > 0
                                    spacing: 1
                                    Repeater {
                                        model: workspaceButton.apps
                                        delegate: AppIcon {
                                            required property var modelData
                                            Layout.preferredWidth: 12
                                            Layout.preferredHeight: 12
                                            iconName: modelData.icon
                                        }
                                    }
                                }
                            }
                            onClicked: rail.desktopState.activateWorkspace(workspaceRow.modelData, rail.output.name, workspace)
                        }
                    }
                }
            }
            MinimizedWindows {
                id: minimized
                Layout.fillWidth: true
                outputName: rail.output.name
                desktopState: rail.desktopState
            }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 61

                SidebarClock {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    date: rail.desktopState.clock.date
                    edgeInset: parent.parent.anchors.margins
                    availableHeight: parent.height
                }
            }
            TileButton {
                Layout.alignment: Qt.AlignHCenter
                glyph: "music"
                hint: rail.desktopState.media.player?.trackTitle || "Media controls"
                selected: rail.desktopState.media.player?.isPlaying ?? false
                onClicked: rail.desktopState.toggle("controls", rail.output.name)
            }
            TileButton {
                Layout.alignment: Qt.AlignHCenter
                glyph: "bell"
                hint: "Notifications · Super + Shift + N"
                onClicked: rail.desktopState.toggle("notifications", rail.output.name)
                Rectangle {
                    visible: rail.desktopState.inbox.unread > 0
                    x: parent.width - 12
                    y: 5
                    width: 7; height: 7; radius: 3.5; color: Theme.accent
                }
            }
            TileButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 5
                glyph: rail.desktopState.media.audio?.muted ? "mute" : "controls"
                hint: "Control center · Super + Shift + C"
                onClicked: rail.desktopState.toggle("controls", rail.output.name)
            }
        }
    }
}
