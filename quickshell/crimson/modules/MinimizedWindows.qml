import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import ".."
import "../components"

ColumnLayout {
    id: taskbar
    required property string outputName
    required property var desktopState

    readonly property int shelfHeight: visible ? tasks.Layout.preferredHeight + 8 : 0
    readonly property var windows: Hyprland.toplevels.values.filter(window => {
        const workspace = window.workspace;
        if (!workspace)
            return false;
        const parked = /^special:crimson-minimized-([A-Za-z0-9_.-]+):[a-f0-9]+$/.exec(workspace.name);
        if (parked) {
            const connected = Quickshell.screens.some(screen => screen.name === parked[1]);
            return outputName === (connected ? parked[1] : desktopState.primary);
        }
        return !workspace.name.startsWith("special:")
            && outputName === (workspace.monitor?.name || window.monitor?.name || desktopState.primary);
    })

    visible: windows.length > 0
    spacing: 5

    Rectangle {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 24
        Layout.preferredHeight: 1
        color: Theme.line
    }

    ListView {
        id: tasks
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(0, Math.min(count, 4) * 37 - spacing)
        spacing: 3
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: taskbar.windows }

        delegate: Item {
            id: row
            required property var modelData
            width: tasks.width
            height: 34

            TileButton {
                id: task
                readonly property var app: taskbar.desktopState.windowApp(row.modelData)
                readonly property bool minimized: row.modelData.workspace?.name?.startsWith("special:crimson-minimized-") ?? false
                readonly property bool active: row.modelData.activated && !minimized

                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(36, parent.width)
                height: parent.height
                padding: 0
                selected: active
                hint: (minimized ? "Restore " : active ? "Minimize " : "Focus ") + (row.modelData.title || app.name)

                contentItem: Item {
                    AppIcon {
                        anchors.centerIn: parent
                        width: 21
                        height: 21
                        iconName: task.app.icon
                        opacity: task.minimized ? 0.55 : 1
                        scale: task.minimized ? 0.85 : 1
                        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                        Behavior on scale { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                        anchors.horizontalCenter: parent.horizontalCenter
                        height: 2
                        width: task.active ? 14 : 5
                        radius: 1
                        color: task.active ? Theme.accent : Theme.muted
                        opacity: task.minimized ? 0.45 : 1
                        Behavior on width { NumberAnimation { duration: Theme.fast } }
                    }
                }

                onClicked: {
                    const address = String(row.modelData.address ?? "").replace(/^0x/i, "").toLowerCase();
                    if (/^[0-9a-f]+$/.test(address))
                        Quickshell.execDetached(["hyprctl", "eval",
                            'crimson_minimize.toggle("0x' + address + '")']);
                }
            }
        }

        add: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.fast }
        }
    }
}
