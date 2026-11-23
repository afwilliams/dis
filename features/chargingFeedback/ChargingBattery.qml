import QtQuick
import qs.features.status.battery

Item {
    id: root

    required property real percentage

    readonly property real normalizedPercentage: Math.max(
        0,
        Math.min(100, percentage)
    )

    implicitWidth: 70
    implicitHeight: 28

    Rectangle {
        id: body

        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
        }

        width: 64
        height: 28
        radius: 7
        color: "#111111"
        border.width: 2
        border.color: "#7bd88f"

        Rectangle {
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
                margins: 4
            }

            width: (parent.width - 8) * root.normalizedPercentage / 100
            radius: 3
            color: "#7bd88f"

            Behavior on width {
                NumberAnimation {
                    duration: 600
                    easing.type: Easing.OutCubic
                }
            }
        }

        BatteryChargingMark {
            anchors.centerIn: parent
            width: 12
            height: 18
            color: "#f9e2af"
        }
    }

    Rectangle {
        anchors {
            left: body.right
            leftMargin: 2
            verticalCenter: parent.verticalCenter
        }

        width: 4
        height: 12
        radius: 2
        color: "#7bd88f"
    }
}
