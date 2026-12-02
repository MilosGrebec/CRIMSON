import QtQuick
import Quickshell
import Quickshell.Io
import "../components"

QuickPicker {
    id: clipboard
    required property var desktopState
    readonly property string helper: Quickshell.shellPath("bin/clipboard.py")
    property var history: []
    property string error: ""
    property string image: ""
    property string requestedId: ""
    previewImage: image

    placeholder: "Search copied text or images"
    emptyText: error || "Clipboard history is empty"
    entries: history.filter(entry => entry.title.toLowerCase().includes(query.trim().toLowerCase()))

    function focusPage() {
        focusSearch();
        if (!listing.running)
            listing.running = true;
    }

    onSelectedChanged: {
        image = "";
        if (selected?.image)
            previewDelay.restart();
    }

    onAccepted: entry => {
        if (copy.running)
            return;
        copy.command = ["python3", helper, "copy", entry.id];
        copy.running = true;
    }

    Process {
        id: listing
        command: ["python3", clipboard.helper, "list"]
        environment: clipboard.desktopState.clipboardHistory.settings
        stdout: StdioCollector {
            onStreamFinished: {
                try { clipboard.history = JSON.parse(text); }
                catch (err) { clipboard.error = "Could not read clipboard history"; }
            }
        }
    }

    Timer {
        id: previewDelay
        interval: 110
        onTriggered: {
            if (!clipboard.selected?.image)
                return;
            if (preview.running) {
                restart();
                return;
            }
            clipboard.requestedId = clipboard.selected.id;
            preview.command = ["python3", clipboard.helper, "preview", clipboard.requestedId];
            preview.running = true;
        }
    }

    Process {
        id: preview
        environment: clipboard.desktopState.clipboardHistory.settings
        stdout: StdioCollector {
            onStreamFinished: {
                const selection = clipboard.selected;
                if (selection?.id === clipboard.requestedId && text.startsWith("data:image/"))
                    clipboard.image = text.trim();
            }
        }
    }

    Process {
        id: copy
        environment: clipboard.desktopState.clipboardHistory.settings
        onExited: (code, status) => {
            if (code === 0 && clipboard.desktopState.panel === "clipboard")
                clipboard.desktopState.panel = "";
            else if (code !== 0)
                clipboard.error = "This clipboard item is no longer available";
        }
    }
}
