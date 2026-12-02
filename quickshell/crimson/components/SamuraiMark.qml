import QtQuick

Item {
    id: mark
    readonly property url artwork: Qt.resolvedUrl("../assets/samurai-original.png")
    property bool imageReady: false

    Glyph {
        anchors.centerIn: parent
        width: 24
        height: 24
        name: "mark"
        visible: !mark.imageReady
    }

    Canvas {
        id: icon
        anchors.centerIn: parent
        width: Math.min(36, parent.width)
        height: Math.min(36, parent.height)
        readonly property string imageKey: String(mark.artwork)

        Component.onCompleted: loadImage(imageKey)
        onAvailableChanged: if (available) requestPaint()
        onImageLoaded: requestPaint()

        onPaint: {
            if (!isImageLoaded(imageKey))
                return;
            const ctx = getContext("2d");
            const side = Math.floor(Math.min(width, height));
            if (side < 1)
                return;

            ctx.clearRect(0, 0, width, height);
            // The source rectangle ends just above the Samurai wordmark.
            const scale = side / 836;
            const faceWidth = 774 * scale;
            ctx.drawImage(imageKey, 72, 105, 774, 836,
                          (width - faceWidth) / 2, (height - side) / 2, faceWidth, side);

            // Remove the near-black backdrop at icon resolution.
            const pixels = ctx.getImageData(0, 0, width, height);
            for (let i = 0; i < pixels.data.length; i += 4) {
                const brightness = Math.max(pixels.data[i], pixels.data[i + 1], pixels.data[i + 2]);
                pixels.data[i + 3] = Math.round(pixels.data[i + 3] * Math.max(0, Math.min(1, (brightness - 8) / 37)));
            }
            ctx.putImageData(pixels, 0, 0);
            mark.imageReady = true;
        }
    }
}
