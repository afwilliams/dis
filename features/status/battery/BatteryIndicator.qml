import QtQuick

Item {
    id: root

    visible: batteryState.available
    implicitWidth: batteryIcon.implicitWidth
    implicitHeight: batteryIcon.implicitHeight

    BatteryState {
        id: batteryState
    }

    BatteryIcon {
        id: batteryIcon

        anchors.fill: parent
        percentage: batteryState.percentage
        charging: batteryState.charging
    }
}
