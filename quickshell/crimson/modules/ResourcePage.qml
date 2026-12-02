import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../components"

FocusScope {
    id: page
    required property string kind
    required property bool polling
    readonly property bool cpu: kind === "cpu"
    property var reading: ({ processes: [] })

    function focusPage() { forceActiveFocus(); }
    function size(kib) {
        return kib >= 1048576 ? (kib / 1048576).toFixed(1) + " GiB" : Math.round(kib / 1024) + " MiB";
    }

    onPollingChanged: if (!polling && sample.running) sample.running = false

    Timer {
        interval: 2500
        running: page.polling
        triggeredOnStart: true
        repeat: true
        onTriggered: if (!sample.running) sample.running = true
    }
    Process {
        id: sample
        command: ["python3", Quickshell.shellPath("bin/resources.py"), page.kind]
        onExited: (code, status) => {
            if (code !== 0 && page.polling)
                page.reading = { processes: [], error: "Could not read system telemetry" };
        }
        stdout: StdioCollector {
            onStreamFinished: {
                if (!page.polling || !text.trim())
                    return;
                try { page.reading = JSON.parse(text); }
                catch (err) { page.reading = { processes: [], error: "Could not read system telemetry" }; }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        Ink {
            Layout.fillWidth: true
            text: page.reading.title || page.reading.error || "Reading system telemetry…"
            color: Theme.accent
            font.pixelSize: 19
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Meter {
            visible: !!page.reading.title
            Layout.fillWidth: true
            label: page.cpu ? "CPU LOAD" : "RAM USED"
            fraction: page.cpu ? (page.reading.usage ?? 0) / 100 : (page.reading.used ?? 0) / (page.reading.total || 1)
            valueText: page.cpu ? (page.reading.usage ?? 0) + "%"
                              : page.size(page.reading.used ?? 0) + " / " + page.size(page.reading.total ?? 0)
        }
        Ink {
            visible: !!page.reading.title
            Layout.fillWidth: true
            color: Theme.muted
            text: page.cpu ? "Load average  " + (page.reading.load || []).join("  /  ")
                           : page.size(page.reading.available ?? 0) + " available  ·  " + page.size(page.reading.cache ?? 0) + " cache"
            elide: Text.ElideRight
        }
        Meter {
            visible: !page.cpu && !!page.reading.title
            Layout.fillWidth: true
            label: "SWAP"
            fraction: (page.reading.swapUsed ?? 0) / (page.reading.swap || 1)
            valueText: page.reading.swap
                     ? page.size(page.reading.swapUsed) + " / " + page.size(page.reading.swap)
                     : "Not configured"
        }
        GridLayout {
            visible: page.cpu && !!page.reading.title
            Layout.fillWidth: true
            columns: width > 475 ? 4 : 3
            columnSpacing: 10
            rowSpacing: 6
            Repeater {
                model: (page.reading.threads || []).slice(0, 24)
                delegate: Meter {
                    required property var modelData
                    Layout.fillWidth: true
                    label: "CPU " + modelData.name
                    fraction: modelData.value / 100
                    valueText: modelData.value + "%"
                }
            }
        }
        Caption {
            visible: !!page.reading.title
            Layout.fillWidth: true
            text: page.cpu ? "TOP CPU PROCESSES  ·  100% = ONE LOGICAL CPU" : "TOP PROCESSES  ·  RESIDENT MEMORY (RSS)"
            color: Theme.accent
            elide: Text.ElideRight
        }
        ListView {
            id: processes
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: page.reading.processes
            clip: true
            spacing: 4
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Card {
                id: process
                required property var modelData
                width: processes.width - 8
                height: 39
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 9
                    Ink { Layout.fillWidth: true; text: process.modelData.name; elide: Text.ElideRight }
                    Caption { text: String(process.modelData.pid) }
                    Ink {
                        color: Theme.muted
                        text: page.cpu ? process.modelData.value + "%" : page.size(process.modelData.value)
                    }
                }
            }
            Ink {
                anchors.centerIn: parent
                visible: !!page.reading.title && !processes.count
                text: page.cpu ? "No active processes in this sample" : "No processes reported"
                color: Theme.muted
            }
        }
    }
}
