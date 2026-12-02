import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../components"

PanelWindow {
    id: drawer
    // Keep the outgoing page mounted while the surface animates out.
    required property var output
    required property var desktopState
    readonly property bool open: desktopState.panel !== "" && desktopState.panelScreen === output.name
    property string page: "launcher"
    property real reveal: open ? 1 : 0
    Behavior on reveal { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
    onOpenChanged: if (open) page = desktopState.panel
    Connections {
        target: drawer.desktopState
        function onPanelChanged() { if (drawer.open) drawer.page = drawer.desktopState.panel; }
    }

    screen: output
    visible: open || reveal > 0
    anchors { left: true; right: true; top: true; bottom: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "crimson-drawer"
    mask: Region { width: drawer.open ? drawer.width : 0; height: drawer.open ? drawer.height : 0 }

    Item {
        id: backdrop
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: drawer.desktopState.panel = ""
        Rectangle { anchors.fill: parent; color: "#09090c"; opacity: 0.62 * drawer.reveal }
        MouseArea { anchors.fill: parent; onClicked: drawer.desktopState.panel = "" }

        Card {
            id: frame
            readonly property bool centered: ["launcher", "shortcuts", "overview", "clipboard", "gpu", "cpu", "ram"].includes(drawer.page)
            width: Math.min(parent.width - 32, centered ? (drawer.page === "launcher" ? 752 : drawer.page === "overview" ? 760 : 596) : 428)
            height: Math.min(parent.height - 44, drawer.page === "power" ? 344 : centered ? (drawer.page === "launcher" ? 592 : 558) : 650)
            x: centered ? (parent.width - width) / 2 : Math.min(82, parent.width - width - 16) - 25 * (1 - drawer.reveal)
            y: centered ? (parent.height - height) / 2 + 24 * (1 - drawer.reveal) : 21
            opacity: drawer.reveal
            readonly property bool hudFrame: ["launcher", "shortcuts", "controls", "notifications", "power"].includes(drawer.page)
            color: frame.hudFrame ? "transparent" : Theme.surface
            border.width: frame.hudFrame ? 0 : 1
            clip: true

            HudPlate {
                anchors.fill: parent
                visible: frame.hudFrame
                accent: drawer.page === "notifications" ? "#7ae2ef" : Theme.accent
            }

            MouseArea { anchors.fill: parent }
            Rectangle { visible: !frame.hudFrame; x: 19; width: 54; height: 2; color: Theme.accent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 19
                spacing: 13

                RowLayout {
                    visible: drawer.page !== "launcher"
                    Layout.fillWidth: true
                    spacing: 11
                    Glyph {
                        name: frame.centered ? "apps" : drawer.page === "notifications" ? "bell" : "controls"
                        ink: Theme.accent; Layout.preferredWidth: 24; Layout.preferredHeight: 24
                    }
                    Ink {
                        Layout.fillWidth: true
                        text: ({ launcher: "Applications", shortcuts: "Keyboard shortcuts", controls: "Control center", notifications: "Notifications", power: "Power",
                                 overview: "Open windows", clipboard: "Clipboard history", gpu: "GPU details", cpu: "CPU details", ram: "RAM details" })[drawer.page]
                        font.pixelSize: 25
                        font.weight: Font.DemiBold
                    }
                    TileButton {
                        id: powerButton
                        objectName: "crimsonPowerButton"
                        visible: drawer.page === "controls"
                        hint: qsTr("Power menu")
                        onClicked: drawer.desktopState.toggle("power", drawer.output.name)

                        contentItem: Item {
                            Canvas {
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                property color ink: Theme.accent
                                onInkChanged: requestPaint()
                                onPaint: {
                                    const ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    ctx.strokeStyle = ink;
                                    ctx.lineWidth = 1.65;
                                    ctx.lineCap = "round";
                                    ctx.beginPath();
                                    ctx.arc(10, 10.5, 6.1, -Math.PI / 4, 5 * Math.PI / 4);
                                    ctx.moveTo(10, 2.5);
                                    ctx.lineTo(10, 9.5);
                                    ctx.stroke();
                                }
                            }
                        }
                    }
                    TileButton {
                        id: restartButton
                        objectName: "crimsonRestartButton"
                        visible: drawer.page === "controls"
                        hint: qsTr("Restart")
                        onClicked: {
                            drawer.desktopState.toggle("power", drawer.output.name);
                            Qt.callLater(() => {
                                if (drawer.open && drawer.page === "power" && pageLoader.item)
                                    pageLoader.item.selectAction("Restart");
                            });
                        }

                        contentItem: Item {
                            Canvas {
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                readonly property color ink: restartButton.hovered || restartButton.visualFocus
                                                             ? Theme.accent : Theme.muted
                                onInkChanged: requestPaint()
                                onPaint: {
                                    const ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    ctx.strokeStyle = ink;
                                    ctx.lineWidth = 1.65;
                                    ctx.lineCap = "round";
                                    ctx.lineJoin = "round";
                                    ctx.beginPath();
                                    ctx.arc(10, 10, 6, -Math.PI / 2, 7 * Math.PI / 6);
                                    ctx.moveTo(4.8, 2.5);
                                    ctx.lineTo(4.8, 7);
                                    ctx.lineTo(9.2, 7);
                                    ctx.stroke();
                                }
                            }
                        }
                    }
                    TileButton {
                        glyph: "close"; hint: "Close · Esc"
                        onClicked: drawer.desktopState.panel = ""
                    }
                }

                Loader {
                    id: pageLoader
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    active: drawer.visible
                    focus: true
                    sourceComponent: ({ launcher: launcherPage, shortcuts: shortcutsPage, controls: controlsPage, notifications: notificationsPage, power: powerPage,
                                        overview: overviewPage, clipboard: clipboardPage, gpu: gpuPage, cpu: cpuPage, ram: ramPage })[drawer.page]
                    onLoaded: if (drawer.open && item) item.focusPage()
                    Connections {
                        target: drawer
                        function onOpenChanged() {
                            if (drawer.open && pageLoader.item)
                                Qt.callLater(() => { if (drawer.open && pageLoader.item) pageLoader.item.focusPage(); });
                        }
                    }
                }
            }
        }
    }

    Component { id: overviewPage; WorkspaceOverview { desktopState: drawer.desktopState } }
    Component { id: clipboardPage; ClipboardPage { desktopState: drawer.desktopState } }
    Component { id: cpuPage; ResourcePage { kind: "cpu"; polling: drawer.open && drawer.desktopState.panel === "cpu" } }
    Component { id: ramPage; ResourcePage { kind: "ram"; polling: drawer.open && drawer.desktopState.panel === "ram" } }
    Component { id: gpuPage; GpuPage { polling: drawer.open && drawer.desktopState.panel === "gpu" } }
    Component { id: shortcutsPage; ShortcutsPage {} }
    Component { id: launcherPage; Launcher { desktopState: drawer.desktopState } }
    Component { id: controlsPage; ControlCenter { desktopState: drawer.desktopState; hostWindow: drawer } }
    Component {
        id: powerPage
        PowerMenu {
            desktopState: drawer.desktopState
            outputName: drawer.output.name
            opened: drawer.open
        }
    }
    Component { id: notificationsPage; NotificationCenter { desktopState: drawer.desktopState } }
}
