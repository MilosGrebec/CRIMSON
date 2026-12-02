import QtQuick
import QtQuick.Layouts
import ".."
import "../components"

TileButton {
    id: metric
    required property string label
    required property real value
    property var history: []
    readonly property color signalColor: "#7ae2ef"
    readonly property real level: Number.isFinite(value) && value >= 0
        ? Math.min(1, value / 100) : 0
    hint: label + " details"

    function record() {
        if (!Number.isFinite(value) || value < 0) {
            history = [];
            return;
        }
        history = history.slice(-23).concat(Math.max(0, Math.min(100, value)));
    }
    Component.onCompleted: { if (history.length === 0) record(); }
    onValueChanged: record()

    contentItem: ColumnLayout {
        spacing: 5
        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            Caption {
                text: metric.label
                font.letterSpacing: 0.7
                color: "#c3d4e9"
            }
            Item { Layout.fillWidth: true }
            Ink {
                text: metric.value >= 0 ? Math.round(metric.value) + "%" : "—"
                font.family: Theme.mono
                font.pixelSize: 20
                color: metric.signalColor
                font.weight: Font.DemiBold
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 3
            Repeater {
                model: 10
                Rectangle {
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 3
                    color: (index + 1) <= Math.round(metric.level * 10) ? metric.signalColor : "#26374b"
                }
            }
        }

        Canvas {
            id: graph
            Layout.fillWidth: true
            Layout.preferredHeight: 27
            readonly property var samples: metric.history
            onSamplesChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const bottom = height - 2;
                ctx.strokeStyle = Theme.line;
                ctx.lineWidth = 1;
                ctx.beginPath();
                ctx.moveTo(0, bottom + 0.5);
                ctx.lineTo(width, bottom + 0.5);
                ctx.stroke();
                if (samples.length === 0)
                    return;

                const first = samples.length === 1 ? 0 : Math.max(0, width - 2 - (samples.length - 1) * 8);
                const step = (width - 2 - first) / Math.max(1, samples.length - 1);
                ctx.strokeStyle = metric.signalColor;
                ctx.lineWidth = 1.5;
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(first + 1, bottom - samples[0] / 100 * (height - 4));
                for (let i = 1; i < samples.length; i++)
                    ctx.lineTo(first + 1 + i * step, bottom - samples[i] / 100 * (height - 4));
                if (samples.length === 1)
                    ctx.lineTo(width - 1, bottom - samples[0] / 100 * (height - 4));
                ctx.stroke();
            }
        }
    }
}
