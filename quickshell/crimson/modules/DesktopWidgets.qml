import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../components"

PanelWindow {
    id: desktop
    required property var output
    required property var desktopState
    required property bool showWidgets
    // CRIMSON desktop panels
    readonly property string monitorOutput: "DP-2"
    readonly property bool hasMonitorOutput: Quickshell.screens.some(screen => screen.name === monitorOutput)
    readonly property bool showMonitorWidgets: output.name === monitorOutput
        && !desktopState.gaming && !(desktopState.fullscreenState?.outputs?.includes(output.name) ?? false)
    readonly property bool showPrimaryCards: showWidgets && !hasMonitorOutput
    screen: output
    visible: showWidgets || showMonitorWidgets || desktopState.preview
    anchors { top: true; left: true; bottom: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "crimson-desktop"
    color: "transparent"
    mask: Region {
        Region { item: desktop.showPrimaryCards ? player : null }
        Region { item: desktop.showPrimaryCards ? gpuMeter : null }
        Region { item: desktop.showPrimaryCards ? cpuMeter : null }
        Region { item: desktop.showPrimaryCards ? ramMeter : null }
        Region { item: desktop.showMonitorWidgets && monitorWidgets.item?.playerCard.visible ? monitorWidgets.item.playerCard : null }
        Region { item: desktop.showMonitorWidgets ? monitorWidgets.item?.statsCard ?? null : null }
    }

    Image {
        anchors.fill: parent
        visible: desktop.desktopState.preview
        source: visible ? Qt.resolvedUrl("../assets/crimson-city.jpg") : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Item {
        visible: desktop.showWidgets
        x: Math.min(118, Math.round(parent.width * 0.12))
        y: Math.min(110, Math.round(parent.height * 0.11))
        width: Math.min(354, parent.width - x - 22)
        height: widgetStack.implicitHeight

        ColumnLayout {
            id: widgetStack
            width: parent.width
            spacing: 10

            HudClock {
                Layout.alignment: Qt.AlignLeft
                Layout.preferredWidth: Math.min(264, widgetStack.width)
                Layout.preferredHeight: implicitHeight
                Layout.bottomMargin: 5
                output: desktop.output
                date: desktop.desktopState.clock.date
            }
            Card {
                visible: desktop.showPrimaryCards
                Layout.fillWidth: true
                Layout.preferredHeight: 151
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 9
                    RowLayout {
                        Layout.fillWidth: true
                        Caption { text: "SYSTEM"; color: Theme.accent }
                        Item { Layout.fillWidth: true }
                        Caption {
                            text: desktop.desktopState.stats.temperature >= 0 ? desktop.desktopState.stats.temperature + "°C" : ""
                        }
                    }
                    Meter {
                        Layout.fillWidth: true
                        id: cpuMeter
                        label: "CPU"
                        TapHandler { onTapped: desktop.desktopState.toggle("cpu", desktop.output.name) }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        fraction: desktop.desktopState.stats.cpu / 100
                        valueText: desktop.desktopState.stats.cpu < 0 ? "—" : desktop.desktopState.stats.cpu + "%"
                    }
                    Meter {
                        Layout.fillWidth: true
                        id: ramMeter
                        label: "RAM"
                        TapHandler { onTapped: desktop.desktopState.toggle("ram", desktop.output.name) }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        fraction: desktop.desktopState.stats.memory / 100
                        valueText: desktop.desktopState.stats.memory < 0 ? "—" : desktop.desktopState.stats.memoryUsed + " / "
                                   + desktop.desktopState.stats.memoryTotal + " GiB"
                    }
                    Meter {
                        Layout.fillWidth: true
                        id: gpuMeter
                        label: "GPU"
                        TapHandler { onTapped: desktop.desktopState.toggle("gpu", desktop.output.name) }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        fraction: desktop.desktopState.stats.gpu / 100
                        valueText: desktop.desktopState.stats.gpu < 0 ? "—" : desktop.desktopState.stats.gpu + "%"
                    }
                }
            }
            MusicCard {
                id: player
                visible: desktop.showPrimaryCards
                Layout.fillWidth: true
                media: desktop.desktopState.media
            }
        }
    }

    Loader {
        id: monitorWidgets
        active: desktop.output.name === desktop.monitorOutput
        visible: desktop.showMonitorWidgets
        width: Math.min(416, parent.width - 48)
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: Math.min(110, Math.round(parent.height * 0.11))
        anchors.rightMargin: Math.min(78, Math.round(parent.width * 0.05))
        sourceComponent: DesktopMonitorWidgets {
            desktopState: desktop.desktopState
            outputName: desktop.output.name
        }
    }
}
