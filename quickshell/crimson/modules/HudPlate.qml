import QtQuick
import QtQuick.Shapes
import ".."

Shape {
    id: plate
    property color accent: Theme.accent

    ShapePath {
        fillColor: "#f00a101c"
        strokeColor: "#46546c"
        strokeWidth: 1
        startX: 0.5
        startY: 0.5
        PathLine { x: plate.width - 18; y: 0.5 }
        PathLine { x: plate.width - 0.5; y: 18 }
        PathLine { x: plate.width - 0.5; y: plate.height - 0.5 }
        PathLine { x: 0.5; y: plate.height - 0.5 }
        PathLine { x: 0.5; y: 0.5 }
    }

    Rectangle {
        x: 16
        width: 34
        height: 2
        color: plate.accent
    }
}
