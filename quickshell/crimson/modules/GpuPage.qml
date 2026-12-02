import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../components"

FocusScope {
    id: page
    required property bool polling
    property var reading: ({ devices: [], processes: [] })
    readonly property var device: reading.devices[0] ?? null

    function focusPage() { forceActiveFocus(); }
    function show(value, unit) { return value === null || value === undefined ? "—" : value + unit; }

    Timer {
        interval: 3000
        running: page.polling
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!sample.running) sample.running = true
    }

    Process {
        id: sample
        command: ["python3", Quickshell.shellPath("bin/gpu.py")]
        onExited: (code, status) => {
            if (code !== 0 && page.polling)
                page.reading = { devices: [], processes: [], error: "Could not read GPU telemetry" };
        }
        stdout: StdioCollector {
            onStreamFinished: {
                if (!page.polling || !text.trim())
                    return;
                try { page.reading = JSON.parse(text); }
                catch (err) { page.reading = { devices: [], processes: [], error: "Could not read GPU telemetry" }; }
            }
        }
    }

    onPollingChanged: if (!polling && sample.running) sample.running = false

    ColumnLayout {
        anchors.fill: parent
        spacing: 11
        Ink {
            Layout.fillWidth: true
            text: page.device?.name || page.reading.error || "Reading NVIDIA GPU…"
            color: Theme.accent
            font.pixelSize: 19
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Meter {
            Layout.fillWidth: true
            visible: page.device !== null
            label: "GPU LOAD"
            fraction: (page.device?.usage ?? 0) / 100
            valueText: page.show(page.device?.usage, "%")
        }
        Meter {
            Layout.fillWidth: true
            visible: page.device !== null
            label: "VRAM"
            fraction: (page.device?.used ?? 0) / (page.device?.total || 1)
            valueText: page.show(page.device?.used, " MiB") + " / " + page.show(page.device?.total, " MiB")
        }
        Ink {
            Layout.fillWidth: true
            visible: page.device !== null
            text: page.show(page.device?.temp, "°C") + "  ·  " + (page.device?.power ? page.device.power + " W" : "—")
            color: Theme.muted
        }
        Caption {
            Layout.fillWidth: true
            visible: page.device !== null
            text: "GPU PROCESSES" + (page.reading.source ? "  ·  " + page.reading.source.toUpperCase() : "")
            color: Theme.accent
        }
        ListView {
            id: processes
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: page.reading.processes.filter(row => row.gpu === page.device?.index)
            clip: true
            spacing: 4
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Card {
                id: process
                required property var modelData
                width: processes.width - 8
                height: 42
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 9
                    Ink {
                        Layout.fillWidth: true
                        text: process.modelData.name
                        elide: Text.ElideMiddle
                    }
                    Caption { text: process.modelData.pid + "  " + process.modelData.kind }
                    Ink { text: page.show(process.modelData.usage, "%"); color: Theme.muted }
                    Ink { text: page.show(process.modelData.memory, " MiB"); color: Theme.muted }
                }
            }
            Ink {
                anchors.centerIn: parent
                visible: page.device !== null && !processes.count
                text: "No GPU processes reported"
                color: Theme.muted
            }
        }
    }
}
