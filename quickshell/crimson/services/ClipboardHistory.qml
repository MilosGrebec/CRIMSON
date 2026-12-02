import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: history
    required property bool enabled
    readonly property string database: String(Quickshell.env("XDG_STATE_HOME") ||
        (String(Quickshell.env("HOME")) + "/.local/state")) + "/crimson-clipboard/history.db"
    readonly property var settings: ({ CLIPHIST_DB_PATH: database, CLIPHIST_MAX_ITEMS: "60" })

    Process {
        running: history.enabled
        command: ["wl-paste", "--type", "text", "--watch", "cliphist", "store"]
        environment: history.settings
    }
    Process {
        running: history.enabled
        command: ["wl-paste", "--type", "image", "--watch", "cliphist", "store"]
        environment: history.settings
    }
}
