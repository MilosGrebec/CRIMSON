import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import ".."
import "../components"

FocusScope {
    id: center
    required property var desktopState
    required property var hostWindow
    readonly property var audio: desktopState.media.audio
    readonly property var mic: desktopState.media.mic
    property string networkError: ""
    function focusPage() {
        if (volume.enabled)
            volume.forceActiveFocus();
    }

    Process {
        id: networkCommand
        onExited: code => {
            center.networkError = code ? "Wi-Fi control failed" : "";
            center.desktopState.stats.refresh();
        }
    }

    ScrollView {
        id: scroller
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroller.availableWidth - 3
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 7
                Repeater {
                    model: [
                        { label: "Wi-Fi", icon: "net", active: center.desktopState.stats.wifi,
                          available: center.desktopState.stats.networkManager && !networkCommand.running,
                          state: center.desktopState.stats.networkManager ? (center.desktopState.stats.wifi ? "On" : "Off") : "Unavailable",
                          action: () => {
                              networkCommand.command = ["nmcli", "radio", "wifi", center.desktopState.stats.wifi ? "off" : "on"];
                              networkCommand.running = true;
                          } },
                        { label: "DND", icon: "bell", active: center.desktopState.dnd, available: true,
                          state: center.desktopState.dnd ? "On" : "Off",
                          action: () => center.desktopState.dnd = !center.desktopState.dnd },
                        { label: "Gaming", icon: "game", active: center.desktopState.gaming, available: true,
                          state: center.desktopState.gaming ? "On" : "Off",
                          action: () => center.desktopState.toggleGaming() }
                    ]
                    TileButton {
                        id: shortcut
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 70
                        selected: modelData.active
                        enabled: modelData.available
                        hint: modelData.label + " · " + modelData.state
                        contentItem: ColumnLayout {
                            spacing: 3
                            Glyph {
                                name: shortcut.modelData.icon
                                ink: shortcut.selected ? Theme.accent : Theme.muted
                                Layout.alignment: Qt.AlignHCenter
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                            }
                            Ink {
                                Layout.alignment: Qt.AlignHCenter
                                text: shortcut.modelData.label
                                font.weight: Font.DemiBold
                                font.pixelSize: 13
                            }
                            Caption {
                                Layout.alignment: Qt.AlignHCenter
                                text: shortcut.modelData.state
                                font.pixelSize: 10
                                font.letterSpacing: 0
                                color: shortcut.selected ? Theme.accent : Theme.muted
                            }
                        }
                        onClicked: modelData.action()
                    }
                }
            }

            Caption {
                visible: text.length > 0
                text: center.networkError || center.desktopState.stats.connection
            }

            Card {
                Layout.fillWidth: true
                Layout.preferredHeight: audioStack.implicitHeight + 26
                color: Theme.background
                ColumnLayout {
                    id: audioStack
                    anchors.fill: parent
                    anchors.margins: 13
                    spacing: 7

                    RowLayout {
                        Layout.fillWidth: true
                        Caption { text: "AUDIO OUTPUT"; color: Theme.accent }
                        Item { Layout.fillWidth: true }
                        Ink {
                            text: center.audio ? Math.round(center.audio.volume * 100) + "%" : "Unavailable"
                            font.family: Theme.mono
                            font.pixelSize: 18
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        TileButton {
                            implicitWidth: 34
                            implicitHeight: 35
                            glyph: center.audio?.muted ? "mute" : "sound"
                            hint: center.audio?.muted ? "Unmute output" : "Mute output"
                            enabled: center.audio !== null
                            selected: center.audio?.muted ?? false
                            onClicked: center.audio.muted = !center.audio.muted
                        }
                        LevelSlider {
                            id: volume
                            Layout.fillWidth: true
                            implicitHeight: 37
                            enabled: center.audio !== null
                            value: Math.min(1, center.audio?.volume ?? 0)
                            Accessible.name: "Output volume"
                            onMoved: if (center.audio) center.audio.volume = value
                        }
                    }
                    AudioOutputs {
                        Layout.fillWidth: true
                        routing: center.desktopState.audioRouting
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 7
                ActionButton {
                    Layout.fillWidth: true
                    glyph: "mic"
                    text: center.mic?.muted ? "Mic muted" : "Microphone"
                    enabled: center.mic !== null
                    selected: center.mic?.muted ?? false
                    onClicked: center.mic.muted = !center.mic.muted
                }
                ActionButton {
                    Layout.fillWidth: true
                    glyph: "sound"
                    text: "Audio mixer"
                    onClicked: {
                        center.desktopState.panel = "";
                        Quickshell.execDetached(["pavucontrol"]);
                    }
                }
            }

            MusicCard {
                Layout.fillWidth: true
                media: center.desktopState.media
                visible: !!media.player
            }

            ComboBox {
                Layout.fillWidth: true
                visible: center.desktopState.media.players.length > 1
                model: center.desktopState.media.players.map(player => player.identity || player.dbusName)
                currentIndex: center.desktopState.media.players.indexOf(center.desktopState.media.player)
                onActivated: index => center.desktopState.media.preferredPlayer = center.desktopState.media.players[index].dbusName
                Accessible.name: "Music player"
            }
            ColumnLayout {
                Layout.fillWidth: true
                visible: SystemTray.items.values.length > 0
                spacing: 6
                Caption { text: "SYSTEM TRAY" }
                Flow {
                    Layout.fillWidth: true
                    spacing: 5
                    Repeater {
                        model: SystemTray.items
                        delegate: Item {
                            id: trayButton
                            required property var modelData
                            width: 34; height: 34
                            Rectangle { anchors.fill: parent; radius: 7; color: trayMouse.containsMouse ? Theme.raised : Theme.background }
                            Image {
                                width: 20; height: 20; anchors.centerIn: parent
                                source: trayButton.modelData.icon
                                fillMode: Image.PreserveAspectFit
                            }
                            MouseArea {
                                id: trayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                onClicked: mouse => {
                                    const item = trayButton.modelData;
                                    if ((mouse.button === Qt.RightButton || item.onlyMenu) && item.hasMenu) {
                                        const pos = trayButton.mapToItem(null, trayButton.width, trayButton.height);
                                        item.display(center.hostWindow, Math.round(pos.x), Math.round(pos.y));
                                    } else if (mouse.button === Qt.MiddleButton) item.secondaryActivate();
                                    else if (mouse.button === Qt.LeftButton) item.activate();
                                }
                            }
                            ToolTip.visible: trayMouse.containsMouse
                            ToolTip.delay: 700
                            ToolTip.text: trayButton.modelData.tooltipTitle || trayButton.modelData.title
                        }
                    }
                }
            }
        }
    }
}
