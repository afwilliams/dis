import QtQuick

Item {
    id: root

    required property real percentage
    required property bool charging

    property real warningThreshold: 50
    property real criticalThreshold: 20
    property color normalColor: "#f5f5f5"
    property color chargingColor: "#7bd88f"
    property color warningColor: "#f9e2af"
    property color lowColor: "#ff5f57"

    readonly property real normalizedPercentage: Math.max(
        0,
        Math.min(100, percentage)
    )
    readonly property bool critical: !charging
        && normalizedPercentage <= criticalThreshold
    readonly property color indicatorColor: charging
        ? chargingColor
        : critical
            ? lowColor
            : normalizedPercentage <= warningThreshold ? warningColor : normalColor
    readonly property string percentageValue: Math.round(normalizedPercentage).toString()

    implicitWidth: 42
    implicitHeight: 15

    onCriticalChanged: {
        if (!critical)
            opacity = 1;
    }

    SequentialAnimation {
        running: root.critical
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "opacity"
            from: 1
            to: 0.35
            duration: 600
            easing.type: Easing.InOutSine
        }

        NumberAnimation {
            target: root
            property: "opacity"
            from: 0.35
            to: 1
            duration: 600
            easing.type: Easing.InOutSine
        }
    }

    Rectangle {
        id: batteryBody

        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
        }

        width: 36
        height: 15
        radius: 3
        color: "transparent"
        border.width: 1
        border.color: root.indicatorColor

        Rectangle {
            id: batteryFill

            x: 2
            y: 2
            width: (parent.width - 4) * root.normalizedPercentage / 100
            height: parent.height - 4
            radius: 1
            color: root.indicatorColor
        }

        Text {
            anchors.fill: parent
            text: root.percentageValue
            visible: !root.charging
            color: "#f5f5f5"
            font.pixelSize: 10
            font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Item {
            x: batteryFill.x
            width: batteryFill.width
            height: parent.height
            visible: !root.charging
            clip: true

            Text {
                x: -parent.x
                width: batteryBody.width
                height: batteryBody.height
                text: root.percentageValue
                color: "#0a0a0a"
                font.pixelSize: 10
                font.weight: Font.Bold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 1
            visible: root.charging

            Text {
                text: root.percentageValue
                color: "#f5f5f5"
                font.pixelSize: 10
                font.weight: Font.Bold
            }

            BatteryChargingMark {
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Rectangle {
        anchors {
            left: batteryBody.right
            leftMargin: 1
            verticalCenter: parent.verticalCenter
        }

        width: 4
        height: 8
        radius: 1
        color: root.indicatorColor
    }
}
