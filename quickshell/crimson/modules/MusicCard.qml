import QtQuick
import QtQuick.Layouts
import ".."
import "../components"

Card {
    id: card
    required property var media
    property bool interactive: true
    property bool visualize: false
    property bool expanded: false
    readonly property bool hasProgress: expanded && !!player?.positionSupported
        && !!player?.lengthSupported && player.length > 0
    readonly property real progress: hasProgress ? Math.max(0, Math.min(1, player.position / player.length)) : 0
    readonly property string trackKey: player?.trackTitle ?? ""

    onTrackKeyChanged: if (expanded && visible) trackFade?.restart()

    NumberAnimation {
        id: trackFade
        target: trackInfo
        property: "opacity"
        from: 0.45
        to: 1
        duration: Theme.motion
    }

    Timer {
        interval: 1000
        repeat: true
        running: card.visible && card.hasProgress && !!card.player?.isPlaying
        onTriggered: card.player.positionChanged()
    }
    readonly property var player: media.player
    implicitWidth: 350
    implicitHeight: visualize ? 215 : expanded ? (hasProgress ? 194 : 181) : 125

    color: expanded ? "transparent" : Theme.glass
    border.width: expanded ? 0 : 1

    HudPlate {
        anchors.fill: parent
        visible: card.expanded
        accent: "#7ae2ef"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: card.expanded ? 17 : 15
        spacing: 7
        Caption { text: "NOW PLAYING"; color: card.expanded ? "#c3d4e9" : Theme.accent; Layout.bottomMargin: card.expanded ? 5 : 0 }
        RowLayout {
            Layout.fillWidth: true
            spacing: 11
            Rectangle {
                Layout.preferredWidth: card.expanded ? 96 : 52
                Layout.preferredHeight: card.expanded ? 96 : 52
                radius: 8
                color: Theme.selected
                clip: true
                Glyph { name: "music"; ink: Theme.accent; anchors.centerIn: parent; width: 24; height: 24 }
                Image {
                    anchors.fill: parent
                    source: card.player?.trackArtUrl ?? ""
                    asynchronous: true
                    sourceSize.width: card.expanded ? 192 : 100
                    sourceSize.height: card.expanded ? 192 : 100
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }
            }
            ColumnLayout {
                id: trackInfo
                Layout.fillWidth: true
                spacing: 4
                Ink {
                    Layout.fillWidth: true
                    text: card.player?.trackTitle || "No track playing"
                    font.weight: Font.DemiBold
                    font.pixelSize: card.expanded ? 18 : 14
                    elide: Text.ElideRight
                }
                Ink {
                    Layout.fillWidth: true
                    text: card.player?.trackArtist || card.player?.identity || "Open a media app"
                    color: Theme.muted
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
            RowLayout {
                visible: card.interactive
                spacing: 0
                TileButton {
                    implicitWidth: 30; implicitHeight: 36; glyphSize: 16
                    glyph: "previous"; hint: "Previous track"
                    enabled: card.player?.canGoPrevious ?? false
                    opacity: enabled ? 1 : 0.35
                    onClicked: card.player.previous()
                }
                TileButton {
                    implicitWidth: 32; implicitHeight: 36; glyphSize: 18
                    glyph: card.player?.isPlaying ? "pause" : "play"
                    hint: card.player?.isPlaying ? "Pause" : "Play"
                    selected: enabled
                    enabled: card.player?.canTogglePlaying ?? false
                    opacity: enabled ? 1 : 0.35
                    onClicked: card.player.togglePlaying()
                }
                TileButton {
                    implicitWidth: 30; implicitHeight: 36; glyphSize: 16
                    glyph: "next"; hint: "Next track"
                    enabled: card.player?.canGoNext ?? false
                    opacity: enabled ? 1 : 0.35
                    onClicked: card.player.next()
                }
            }
        }
        Rectangle {
            visible: card.hasProgress && !card.visualize
            Layout.fillWidth: true
            Layout.preferredHeight: 3
            radius: 2
            color: Theme.line

            Rectangle {
                width: parent.width * card.progress
                height: parent.height
                radius: parent.radius
                color: "#7ae2ef"
            }
        }

        AudioSpectrum {
            visible: card.visualize
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            playing: !!card.player?.isPlaying
            progress: card.progress
        }
    }
}
