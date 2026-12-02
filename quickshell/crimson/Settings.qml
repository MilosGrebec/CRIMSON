pragma Singleton
import QtQuick

QtObject {
    readonly property string primaryOutput: "DP-2"
    readonly property var compactOutputs: ["HDMI-A-2"]
    readonly property var workspaceIds: [1,2,3,4,5,6,7,8,9,10]
    readonly property var pins: [
        { id: "kitty", name: "Kitty", icon: "terminal", command: ["kitty"] },
        { id: "firefox", name: "Firefox", icon: "browser", command: ["firefox"] },
        { id: "org.kde.dolphin", name: "Dolphin", icon: "folder", command: ["dolphin"] },
        { id: "steam", name: "Steam", icon: "game", command: ["steam"] }
    ]
}
