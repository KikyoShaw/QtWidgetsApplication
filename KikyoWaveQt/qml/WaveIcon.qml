import QtQuick 2.12

Item {
    id: root
    property string name: "grid"
    property real size: 22
    property color color: "#ffffff"
    width: size
    height: size

    Canvas {
        id: drawing
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            var c = getContext("2d");
            c.reset();
            c.scale(width / 24, height / 24);
            c.strokeStyle = root.color;
            c.fillStyle = root.color;
            c.lineWidth = 1.65;
            c.lineCap = "round";
            c.lineJoin = "round";
            function path(points, close) {
                c.beginPath();
                c.moveTo(points[0][0], points[0][1]);
                for (var i = 1; i < points.length; ++i)
                    c.lineTo(points[i][0], points[i][1]);
                if (close) c.closePath();
                c.stroke();
            }
            function circle(x, y, r, fill) {
                c.beginPath(); c.arc(x, y, r, 0, Math.PI * 2);
                if (fill) c.fill(); else c.stroke();
            }
            switch (root.name) {
            case "search":
                circle(10.5, 10.5, 6.5, false); path([[15.5, 15.5], [21, 21]], false); break;
            case "grid":
                c.strokeRect(3.5, 3.5, 6, 6); c.strokeRect(14.5, 3.5, 6, 6);
                c.strokeRect(3.5, 14.5, 6, 6); c.strokeRect(14.5, 14.5, 6, 6); break;
            case "heart":
                c.beginPath(); c.moveTo(12, 20);
                c.bezierCurveTo(9, 17.5, 3, 13.4, 3, 8.5);
                c.bezierCurveTo(3, 3.5, 9, 2.8, 12, 7);
                c.bezierCurveTo(15, 2.8, 21, 3.5, 21, 8.5);
                c.bezierCurveTo(21, 13.4, 15, 17.5, 12, 20); c.closePath(); c.stroke(); break;
            case "user":
                circle(12, 8, 3.5, false);
                c.beginPath(); c.arc(12, 21, 7, Math.PI, Math.PI * 2); c.stroke(); break;
            case "settings":
                c.beginPath();
                for (var j = 0; j < 32; ++j) {
                    var a = j * Math.PI / 16;
                    var r = (j % 4 === 0 || j % 4 === 3) ? 9 : 7.2;
                    var px = 12 + Math.cos(a) * r, py = 12 + Math.sin(a) * r;
                    if (j === 0) c.moveTo(px, py); else c.lineTo(px, py);
                }
                c.closePath(); c.stroke(); circle(12, 12, 3, false); break;
            case "moon":
                c.beginPath(); c.moveTo(19.5, 15.3);
                c.bezierCurveTo(10.7, 19.8, 4.1, 12, 9.1, 4.1);
                c.bezierCurveTo(0.2, 7, 2.5, 21, 12, 21);
                c.bezierCurveTo(15.5, 21, 18.1, 19, 19.5, 15.3); c.closePath(); c.stroke(); break;
            case "sun":
                circle(12, 12, 4, false);
                for (var k = 0; k < 8; ++k) {
                    var angle = k * Math.PI / 4;
                    path([[12 + Math.cos(angle) * 7, 12 + Math.sin(angle) * 7],
                          [12 + Math.cos(angle) * 10, 12 + Math.sin(angle) * 10]], false);
                }
                break;
            case "minus": path([[5, 12], [19, 12]], false); break;
            case "maximize": c.strokeRect(5, 5, 14, 14); break;
            case "restore":
                path([[8, 4], [20, 4], [20, 16]], false); c.strokeRect(4, 8, 12, 12); break;
            case "x": path([[6, 6], [18, 18]], false); path([[18, 6], [6, 18]], false); break;
            case "skip-back":
                path([[17, 5], [7, 12], [17, 19]], true); path([[5, 5], [5, 19]], false); break;
            case "skip-forward":
                path([[7, 5], [17, 12], [7, 19]], true); path([[19, 5], [19, 19]], false); break;
            case "play": path([[8, 4.5], [19, 12], [8, 19.5]], true); break;
            case "pause": path([[8, 5], [8, 19]], false); path([[16, 5], [16, 19]], false); break;
            case "volume":
                path([[4, 9], [8, 9], [13, 5], [13, 19], [8, 15], [4, 15]], true);
                c.beginPath(); c.arc(12, 12, 6, -0.75, 0.75); c.stroke();
                c.beginPath(); c.arc(12, 12, 9, -0.75, 0.75); c.stroke(); break;
            case "list":
                for (var n = 0; n < 3; ++n) {
                    circle(4, 6 + n * 6, 0.85, true); path([[9, 6 + n * 6], [20, 6 + n * 6]], false);
                }
                break;
            case "chevron-down": path([[6, 9], [12, 15], [18, 9]], false); break;
            case "check": path([[5, 12], [10, 17], [20, 7]], false); break;
            case "arrow-left": path([[11, 5], [4, 12], [11, 19]], false); path([[4, 12], [21, 12]], false); break;
            case "sliders":
                path([[5, 4], [5, 20]], false); path([[12, 4], [12, 20]], false); path([[19, 4], [19, 20]], false);
                c.fillStyle = "#17191c";
                c.fillRect(2, 7, 6, 4); c.strokeRect(2, 7, 6, 4);
                c.fillRect(9, 14, 6, 4); c.strokeRect(9, 14, 6, 4);
                c.fillRect(16, 5, 6, 4); c.strokeRect(16, 5, 6, 4); break;
            default: circle(12, 12, 7, false); break;
            }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }
    onNameChanged: drawing.requestPaint()
    onColorChanged: drawing.requestPaint()
    onSizeChanged: drawing.requestPaint()
}
