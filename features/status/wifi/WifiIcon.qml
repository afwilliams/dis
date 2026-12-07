import QtQuick

Item {
    id: root

    required property bool wifiOn
    required property bool connected
    required property bool connecting
    required property real signalStrength

    property bool signalOnly: false
    property color connectedColor: "#f5f5f5"
    property color disconnectedColor: "#686868"
    property real connectingProgress: 0

    readonly property int signalLevel: {
        if (!connected && !signalOnly)
            return 3;
        if (signalStrength < 0.2)
            return 0;
        if (signalStrength < 0.45)
            return 1;
        if (signalStrength < 0.7)
            return 2;
        return 3;
    }
    readonly property color indicatorColor: connected || signalOnly
        ? connectedColor
        : disconnectedColor
    readonly property bool disconnected: wifiOn
        && !connected
        && !connecting
        && !signalOnly

    implicitWidth: 20
    implicitHeight: 16

    onWifiOnChanged: canvas.requestPaint()
    onConnectedChanged: canvas.requestPaint()
    onConnectingChanged: {
        if (!connecting)
            connectingProgress = 0;

        canvas.requestPaint();
    }
    onSignalLevelChanged: canvas.requestPaint()
    onSignalOnlyChanged: canvas.requestPaint()
    onIndicatorColorChanged: canvas.requestPaint()
    onDisconnectedChanged: canvas.requestPaint()
    onConnectingProgressChanged: canvas.requestPaint()

    SequentialAnimation {
        running: root.connecting
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "connectingProgress"
            from: 0
            to: 1
            duration: 700
            easing.type: Easing.OutCubic
        }

        PauseAnimation {
            duration: 140
        }

        NumberAnimation {
            target: root
            property: "connectingProgress"
            from: 1
            to: 0
            duration: 420
            easing.type: Easing.InOutSine
        }

        PauseAnimation {
            duration: 100
        }
    }

    Canvas {
        id: canvas

        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            const centerX = width / 2;
            const baseline = height - 3.5;
            const startAngle = Math.PI * 1.25;
            const endAngle = Math.PI * 1.75;
            const radii = [4, 7.5, 11];

            ctx.reset();
            ctx.lineWidth = 1.8;
            ctx.lineCap = "round";

            function drawDot(color, opacity) {
                ctx.globalAlpha = opacity;
                ctx.fillStyle = color;
                ctx.beginPath();
                ctx.arc(centerX, baseline, 1.45, 0, Math.PI * 2);
                ctx.fill();
            }

            function drawArc(index, color, opacity) {
                ctx.globalAlpha = opacity;
                ctx.strokeStyle = color;

                ctx.beginPath();
                ctx.arc(
                    centerX,
                    baseline,
                    radii[index],
                    startAngle,
                    endAngle
                );
                ctx.stroke();
            }

            if (root.connecting) {
                drawDot(root.disconnectedColor, 1);

                for (let index = 0; index < radii.length; index++)
                    drawArc(index, root.disconnectedColor, 1);

                const stageCount = 4;
                const scaledProgress = root.connectingProgress * stageCount;
                drawDot(
                    root.connectedColor,
                    Math.max(0, Math.min(1, scaledProgress))
                );

                for (let index = 0; index < radii.length; index++) {
                    drawArc(
                        index,
                        root.connectedColor,
                        Math.max(
                            0,
                            Math.min(1, scaledProgress - index - 1)
                        )
                    );
                }
            } else {
                drawDot(root.indicatorColor, 1);

                for (let index = 0; index < radii.length; index++) {
                    const inactive = index >= root.signalLevel;

                    if (root.connected && inactive && !root.signalOnly)
                        continue;

                    const color = root.signalOnly && inactive
                        ? root.disconnectedColor : root.indicatorColor;
                    drawArc(index, color, 1);
                }
            }

            ctx.globalAlpha = 1;

            if (root.disconnected) {
                ctx.lineWidth = 1.7;
                ctx.strokeStyle = root.connectedColor;
                ctx.beginPath();
                ctx.moveTo(width - 5.5, baseline - 2);
                ctx.lineTo(width - 1.5, baseline + 2);
                ctx.moveTo(width - 1.5, baseline - 2);
                ctx.lineTo(width - 5.5, baseline + 2);
                ctx.stroke();
            }

            if (!root.wifiOn) {
                ctx.lineWidth = 2;
                ctx.strokeStyle = root.disconnectedColor;
                ctx.beginPath();
                ctx.moveTo(3, 1.5);
                ctx.lineTo(width - 3, height - 2);
                ctx.stroke();
            }
        }
    }
}
