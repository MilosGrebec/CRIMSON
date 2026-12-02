import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: wallpaper
    required property bool enabled
    required property bool gaming
    required property bool fullscreen
    readonly property string home: String(Quickshell.env("HOME"))
    readonly property var outputs: ["DP-2", "DP-1"].filter(
        name => Quickshell.screens.some(screen => screen.name === name)
    )
    readonly property string outputKey: outputs.join(",")
    readonly property bool wanted: enabled && !gaming && !fullscreen && outputKey !== ""

    function stopRenderer() {
        if (!renderer?.running)
            return;
        renderer.running = false;
        stopTimeout.restart();
    }

    onWantedChanged: {
        if (!wanted)
            stopRenderer();
        else if (startDelay)
            startDelay.restart();
    }
    onOutputKeyChanged: {
        stopRenderer();
        if (wanted && startDelay)
            startDelay.restart();
    }

    Component.onCompleted: {
        if (wanted)
            startDelay.start();
    }

    Timer {
        id: startDelay
        interval: 3000
        onTriggered: {
            if (!wallpaper.wanted || renderer.running)
                return;
            const scene = wallpaper.home + "/.local/share/Steam/steamapps/workshop/content/431960/1781488893";
            const command = ["linux-wallpaperengine", "--silent", "--fps", "30", "--layer", "background"];
            for (const output of wallpaper.outputs)
                command.push("--screen-root", output, "--bg", scene);
            renderer.command = command;
            renderer.running = true;
        }
    }

    Timer {
        id: stopTimeout
        interval: 1000
        onTriggered: if (renderer.running) renderer.signal(9)
    }

    Process {
        id: renderer
        onExited: (code, status) => stopTimeout.stop()
        stderr: SplitParser {
            onRead: line => console.warn("CRIMSON wallpaper:", line)
        }
    }
}
