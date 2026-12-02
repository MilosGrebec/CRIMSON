import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../components"

PanelWindow {
    id: osd
    required property var output
    required property var media
    required property bool allowed

    readonly property string sinkName: media.sink?.name ?? ""
    readonly property int percent: media.audio && Number.isFinite(media.audio.volume)
                                  ? Math.max(0, Math.round(media.audio.volume * 100)) : -1
    readonly property bool muted: media.audio?.muted ?? false
    readonly property string sinkLabel: {
        if (sinkName.includes("Razer_BlackShark"))
            return "Razer BlackShark";
        if (sinkName.startsWith("alsa_output.pci-0000_04_00.1.")) {
            if (sinkName.endsWith(".hdmi-stereo-extra2"))
                return "ASUS · HDMI 3";
            if (sinkName.endsWith(".hdmi-stereo-extra1"))
                return "LG TV · HDMI 2";
            if (sinkName.endsWith(".hdmi-stereo"))
                return "ASUS · HDMI 1";
        }
        return media.sink?.description || sinkName;
    }

    property bool initialized: false
    property string lastSink: ""
    property int lastPercent: -1
    property bool lastMuted: false
    property bool showing: false
    property real reveal: showing && allowed ? 1 : 0
    Behavior on reveal { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }

    function settle() {
        if (!sinkName || percent < 0)
            return;
        const changed = initialized
            && (lastSink !== sinkName || lastPercent !== percent || lastMuted !== muted);
        initialized = true;
        lastSink = sinkName;
        lastPercent = percent;
        lastMuted = muted;
        if (changed && allowed) {
            showing = true;
            dismiss.restart();
        }
    }

    onSinkNameChanged: debounce?.restart()
    onPercentChanged: debounce?.restart()
    onMutedChanged: debounce?.restart()
    onAllowedChanged: {
        if (!allowed)
            showing = false;
        debounce?.restart();
    }
    Component.onCompleted: debounce.start()

    Timer {
        id: debounce
        interval: 70
        onTriggered: osd.settle()
    }
    Timer {
        id: dismiss
        interval: 1600
        onTriggered: osd.showing = false
    }

    screen: output
    visible: allowed && (showing || reveal > 0)
    anchors { bottom: true }
    margins.bottom: 78
    implicitWidth: 306
    implicitHeight: 82
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "crimson-audio-osd"
    color: "transparent"
    mask: Region { width: 0; height: 0 }

    Item {
        anchors.fill: parent
        opacity: osd.reveal
        transform: Translate { y: 7 * (1 - osd.reveal) }

        HudPlate {
            anchors.fill: parent
            accent: osd.muted ? Theme.accent : "#7ae2ef"
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 15
            anchors.rightMargin: 17
            anchors.topMargin: 14
            anchors.bottomMargin: 13
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 9
                Glyph {
                    name: osd.muted ? "mute" : "sound"
                    ink: osd.muted ? Theme.accent : "#7ae2ef"
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 20
                }
                Ink {
                    Layout.fillWidth: true
                    text: osd.sinkLabel
                    elide: Text.ElideRight
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }
                Caption {
                    text: osd.muted ? "MUTED" : Math.max(0, osd.percent) + "%"
                    color: osd.muted ? "#ff9ca3" : "#7ae2ef"
                    font.letterSpacing: 0.5
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 3
                color: "#2c3b50"
                Rectangle {
                    width: parent.width * (osd.muted ? 0 : Math.min(1, Math.max(0, osd.percent) / 100))
                    height: parent.height
                    color: "#7ae2ef"
                    Behavior on width { NumberAnimation { duration: 110 } }
                }
            }
        }
    }
}
