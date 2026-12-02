import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

Scope {
    id: service
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var audio: sink?.ready ? sink.audio : null
    readonly property var mic: source?.ready ? source.audio : null
    readonly property var players: Mpris.players.values
    property string preferredPlayer: ""
    readonly property var player: players.find(item => item.dbusName === preferredPlayer)
                                  ?? players.find(item => item.isPlaying) ?? players[0] ?? null

    PwObjectTracker { objects: [service.sink, service.source].filter(node => node !== null) }
}
