import QtQuick
import qs.features.status.battery

Item {
    id: root

    required property real percentage
    required property real pulseOpacity

    property color indicatorColor: "#ff5f57"
    property bool charging: false

    readonly property real normalizedPercentage: Math.max(
        0,
        Math.min(100, percentage)
    )

    implicitWidth: 8
    implicitHeight: 14
    opacity: pulseOpacity

    Rectangle {
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
        }

        width: 3
        height: 2
        radius: 1
        color: root.indicatorColor
    }

    Rectangle {
        id: body

        anchors {
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
        }

        width: 8
        height: 12
        radius: 2
        color: "transparent"
        border.width: 1
        border.color: root.indicatorColor

        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                margins: 2
            }

            height: Math.max(
                root.normalizedPercentage > 0 ? 1 : 0,
                (parent.height - 4) * root.normalizedPercentage / 100
            )
            radius: 1
            color: root.indicatorColor
        }

        BatteryChargingMark {
            anchors.centerIn: parent
            visible: root.charging
            width: 4
            height: 7
            color: "#f5f5f5"
        }
    }
}
