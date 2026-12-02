import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../components"

PanelWindow {
    id: dock
    required property var output
    required property var desktopState
    property bool revealed: false
    screen: output
    anchors.bottom: true
    implicitWidth: Math.min(output.width, Math.max(174, 90 + Settings.pins.length * 60))
    implicitHeight: 88
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "crimson-dock"
    mask: Region {
        x: 0
        y: dock.revealed ? Math.max(0, Math.floor(body.y)) : dock.height - 6
        width: dock.width
        height: dock.height - y
    }
    onVisibleChanged: if (!visible) { hideDelay.stop(); revealed = false; }

    Timer { id: hideDelay; interval: 360; onTriggered: dock.revealed = false }
    Item {
        anchors.fill: parent
        clip: true
        HoverHandler {
            onHoveredChanged: {
                if (hovered) { hideDelay.stop(); dock.revealed = true; }
                else if (dock.revealed) hideDelay.restart();
            }
        }
        Card {
            id: body
            x: (parent.width - width) / 2
            y: dock.revealed ? 7 : dock.height
            width: parent.width - 16
            height: 65
            opacity: dock.revealed ? 1 : 0
            Behavior on y { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }

            RowLayout {
                anchors.centerIn: parent
                spacing: 8

                TileButton {
                    glyph: "apps"
                    hint: "Open launcher"
                    onClicked: dock.desktopState.toggle("launcher", dock.output.name)
                }
                Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 28; color: Theme.line }
                Repeater {
                    model: Settings.pins
                    delegate: AbstractButton {
                        id: pin
                        required property var modelData
                        readonly property var entry: DesktopEntries.byId(modelData.id) ?? DesktopEntries.heuristicLookup(modelData.id)
                        readonly property var runningWindow: dock.desktopState.windowFor(modelData.id)
                        implicitWidth: 48
                        implicitHeight: 48
                        hoverEnabled: true
                        Accessible.name: modelData.name
                        ToolTip.visible: hovered
                        ToolTip.text: modelData.name
                        ToolTip.delay: 550

                        background: Rectangle {
                            radius: 9
                            color: pin.down ? Theme.crimson : pin.hovered ? Theme.raised : Theme.background
                            border.color: pin.runningWindow?.activated ? Theme.crimson : Theme.line
                            border.width: 1
                            Behavior on color { ColorAnimation { duration: Theme.fast } }
                        }
                        contentItem: Item {
                            AppIcon {
                                width: 29
                                height: 29
                                anchors.centerIn: parent
                                iconName: pin.entry?.icon ?? ""
                                fallback: pin.modelData.icon
                            }
                            Rectangle {
                                visible: pin.runningWindow !== null
                                width: 13; height: 2; radius: 1
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 3
                                color: Theme.accent
                            }
                        }
                        onClicked: {
                            if (runningWindow) dock.desktopState.focusWindow(runningWindow);
                            else if (entry) dock.desktopState.launch(entry);
                            else Quickshell.execDetached({ command: modelData.command });
                        }
                    }
                }
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: 36
            height: 2
            color: Theme.crimson
            opacity: dock.revealed ? 0 : 0.68
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }
    }
}
