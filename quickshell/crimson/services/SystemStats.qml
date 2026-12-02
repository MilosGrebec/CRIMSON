import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: stats
    property bool paused: false
    property int cpu: -1
    property int memory: -1
    property real memoryUsed: 0
    property real memoryTotal: 0
    property int gpu: -1
    property int temperature: -1
    property string connection: ""
    property bool networkManager: false
    property bool wifi: false
    property var previousCpu: null

    function consume(output) {
        try {
            const sample = JSON.parse(output);
            const previous = previousCpu;
            if (previous && sample.cpu[0] > previous[0]) {
                const total = sample.cpu[0] - previous[0];
                const idle = sample.cpu[1] - previous[1];
                cpu = Math.max(0, Math.min(100, Math.round(100 * (1 - idle / total))));
            }
            previousCpu = sample.cpu;
            memory = sample.memory;
            memoryUsed = sample.used;
            memoryTotal = sample.total;
            connection = sample.connection;
            networkManager = sample.networkManager;
            wifi = sample.wifi;
        } catch (error) {
            console.warn("CRIMSON metrics:", error);
        }
    }

    function refresh() {
        if (!sampleProcess.running)
            sampleProcess.running = true;
    }

    Timer { interval: 2500; running: !stats.paused; repeat: true; triggeredOnStart: true; onTriggered: stats.refresh() }
    Timer { interval: 9000; running: !stats.paused; repeat: true; triggeredOnStart: true; onTriggered: gpuProcess.running = true }

    Process {
        id: sampleProcess
        command: ["python3", Quickshell.shellPath("bin/metrics.py")]
        stdout: StdioCollector { onStreamFinished: if (text.trim()) stats.consume(text) }
    }
    Process {
        id: gpuProcess
        command: ["timeout", "3", "nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu", "--format=csv,noheader,nounits"]
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = /^\s*(\d+)\s*,\s*(\d+)/.exec(text);
                stats.gpu = fields ? Number(fields[1]) : -1;
                stats.temperature = fields ? Number(fields[2]) : -1;
            }
        }
        onExited: (code, status) => {
            if (code !== 0) {
                stats.gpu = -1;
                stats.temperature = -1;
            }
        }
    }
}
