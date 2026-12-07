import QtQuick
import qs.features.status.wifi

Item {
    id: root

    signal clicked()

    visible: wifiState.available
    implicitWidth: wifiIcon.implicitWidth
    implicitHeight: wifiIcon.implicitHeight

    WifiState {
        id: wifiState
    }

    MinimalWifiIcon {
        id: wifiIcon

        anchors.fill: parent
        wifiOn: wifiState.wifiOn
        connected: wifiState.connected
        connecting: wifiState.connecting
        signalStrength: wifiState.signalStrength
    }

    MouseArea {
        anchors.fill: parent
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
