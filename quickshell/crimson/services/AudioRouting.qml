import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: routing
    property string error: ""
    readonly property bool running: change.running
    signal finished()

    function select(name) {
        if (running)
            return;
        error = "";
        change.command = ["python3", Quickshell.shellPath("bin/control-audio.py"), "select", name];
        change.running = true;
    }

    Process {
        id: change
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim())
                    routing.error = JSON.parse(text).warning;
            }
        }
        stderr: StdioCollector {
            onStreamFinished: { if (text.trim()) routing.error = text.trim(); }
        }
        onExited: code => {
            if (code !== 0 && !routing.error)
                routing.error = "Could not switch the audio output.";
            routing.finished();
        }
    }
}
