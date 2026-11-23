import QtQuick
import qs.ui.island

IslandSurface {
    id: root

    required property real percentage

    implicitWidth: 300
    implicitHeight: 56
    contentPadding: 12

    contentComponent: Item {
        Row {
            anchors.centerIn: parent
            spacing: 14

            ChargingBattery {
                anchors.verticalCenter: parent.verticalCenter
                percentage: root.percentage
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    text: "Cargando"
                    color: "#f5f5f5"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                Text {
                    text: `${Math.round(root.percentage)}%`
                    color: "#7bd88f"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border.width: 1
        border.color: "#7bd88f"
        z: 2

        SequentialAnimation on opacity {
            loops: Animation.Infinite

            NumberAnimation {
                from: 0.25
                to: 0.9
                duration: 650
                easing.type: Easing.InOutSine
            }

            NumberAnimation {
                from: 0.9
                to: 0.25
                duration: 650
                easing.type: Easing.InOutSine
            }
        }
    }
}
