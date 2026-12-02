import QtQuick
import ".."

Canvas {
    id: glyph
    property string name: "apps"
    property color ink: Theme.ink
    implicitWidth: 22
    implicitHeight: 22
    onNameChanged: requestPaint()
    onInkChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        ctx.scale(width / 24, height / 24);
        ctx.strokeStyle = ink;
        ctx.fillStyle = ink;
        ctx.lineWidth = 1.65;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";

        function line(points) {
            ctx.beginPath();
            ctx.moveTo(points[0], points[1]);
            for (let i = 2; i < points.length; i += 2)
                ctx.lineTo(points[i], points[i + 1]);
            ctx.stroke();
        }
        function circle(x, y, r) {
            ctx.beginPath();
            ctx.arc(x, y, r, 0, 2 * Math.PI);
            ctx.stroke();
        }
        function rect(x, y, w, h) { ctx.strokeRect(x, y, w, h); }

        switch (name) {
        case "mark":
            ctx.beginPath();
            ctx.moveTo(3, 8); ctx.lineTo(12, 3); ctx.lineTo(21, 8);
            ctx.lineTo(17, 11); ctx.lineTo(12, 8); ctx.lineTo(7, 11);
            ctx.lineTo(7, 14); ctx.lineTo(12, 17); ctx.lineTo(17, 14);
            ctx.lineTo(21, 16); ctx.lineTo(12, 21); ctx.lineTo(3, 16);
            ctx.closePath(); ctx.fill(); break;
        case "apps":
            rect(4,4,6,6); rect(14,4,6,6); rect(4,14,6,6); rect(14,14,6,6); break;
        case "controls":
            line([4,7,20,7]); line([4,17,20,17]);
            line([9,4,9,10]); line([15,14,15,20]); break;
        case "bell":
            line([5,17,7,14,7,9,9,6,12,5,15,6,17,9,17,14,19,17,5,17]);
            line([10,20,14,20]); break;
        case "sound": case "mute":
            line([3,9,7,9,12,5,12,19,7,15,3,15,3,9]);
            if (name === "mute") { line([16,9,21,15]); line([21,9,16,15]); }
            else { line([15,9,17,12,15,15]); line([18,6,21,12,18,18]); }
            break;
        case "net":
            line([4,9,8,6,16,6,20,9]); line([7,12,10,10,14,10,17,12]);
            line([10,15,12,14,14,15]); circle(12,18,0.7); break;
        case "game":
            line([7,7,17,7,20,9,22,16,21,19,18,19,15,16,9,16,6,19,3,19,2,16,4,9,7,7]);
            line([6,12,10,12]); line([8,10,8,14]); circle(17,11,0.6); circle(19,14,0.6); break;
        case "music":
            line([9,17,9,6,19,4,19,15]); circle(6,17,3); circle(16,15,3); break;
        case "previous":
            line([6,5,6,19]); line([18,5,8,12,18,19,18,5]); break;
        case "next":
            line([18,5,18,19]); line([6,5,16,12,6,19,6,5]); break;
        case "play":
            line([8,5,19,12,8,19,8,5]); break;
        case "pause":
            line([9,5,9,19]); line([15,5,15,19]); break;
        case "close":
            line([6,6,18,18]); line([18,6,6,18]); break;
        case "search":
            circle(10,10,5.8); line([14.5,14.5,20,20]); break;
        case "terminal":
            rect(3,5,18,14); line([6,8,10,12,6,16]); line([12,15,17,15]); break;
        case "folder":
            line([3,6,9,6,12,9,21,9,21,18,3,18,3,6]); break;
        case "browser":
            circle(12,12,8); line([4,12,20,12]); line([12,4,9,8,9,16,12,20,15,16,15,8,12,4]); break;
        case "arrow":
            line([5,12,19,12,14,7]); line([19,12,14,17]); break;
        case "mic":
            line([9,5,11,3,13,3,15,5,15,12,13,14,11,14,9,12,9,5]);
            line([6,11,6,14,9,17,15,17,18,14,18,11]); line([12,17,12,21]); break;
        }
    }
}
