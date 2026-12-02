import QtQuick

Item {
    id: rain

    // Keep the texture small even on a monitor running at 180 Hz.
    Canvas {
        id: streaks
        width: Math.max(1, Math.round(rain.width * 0.55))
        height: Math.max(1, Math.round(rain.height * 0.55))
        scale: rain.width / width
        transformOrigin: Item.TopLeft
        property var drops: []
        property double lastFrame: 0

        function seed() {
            drops = Array.from({ length: 112 }, (_, i) => ({
                x: Math.random(),
                y: Math.random(),
                layer: i % 3,
                fall: 0.53 + Math.random() * 0.75,
                length: 0.65 + Math.random() * 0.7
            }));
        }

        onPaint: {
            const context = getContext("2d");
            if (drops.length === 0)
                seed();

            const now = Date.now();
            const elapsed = lastFrame ? Math.min((now - lastFrame) / 1000, 0.07) : 0.033;
            lastFrame = now;
            const colors = ["#30bdadb9", "#46e39ba5", "#55f77883"];
            const widths = [0.69, 0.82, 1.1];
            const lengths = [0.022, 0.038, 0.053];

            context.clearRect(0, 0, width, height);
            context.lineCap = "round";
            for (let lane = 0; lane < colors.length; ++lane) {
                context.beginPath();
                for (const drop of drops) {
                    if (drop.layer !== lane)
                        continue;
                    const stride = elapsed * drop.fall;
                    drop.y += stride;
                    drop.x -= stride * 0.17 * height / width;
                    if (drop.y > 1.12) {
                        drop.x = Math.random() * 1.12;
                        drop.y = -0.1;
                    }
                    if (drop.x < -0.09)
                        drop.x += 1.18;
                    const segment = lengths[lane] * height * drop.length;
                    const x = drop.x * width;
                    const y = drop.y * height;
                    context.moveTo(x, y);
                    context.lineTo(x + segment * 0.17, y - segment);
                }
                context.lineWidth = widths[lane];
                context.strokeStyle = colors[lane];
                context.stroke();
            }
        }
    }

    Timer {
        running: rain.visible && rain.width > 1 && rain.height > 1
        repeat: true
        interval: 33
        triggeredOnStart: true
        onTriggered: streaks.requestPaint()
    }
}
