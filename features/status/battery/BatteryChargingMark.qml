import QtQuick

Canvas {
    id: root

    property color color: "#f9e2af"

    implicitWidth: 9
    implicitHeight: 13

    onColorChanged: requestPaint()

    onPaint: {
        const context = getContext("2d");
        context.clearRect(0, 0, width, height);
        context.fillStyle = root.color;
        context.beginPath();
        context.moveTo(width * 0.62, 0);
        context.lineTo(width * 0.12, height * 0.56);
        context.lineTo(width * 0.48, height * 0.56);
        context.lineTo(width * 0.34, height);
        context.lineTo(width, height * 0.36);
        context.lineTo(width * 0.62, height * 0.36);
        context.closePath();
        context.fill();
    }
}
