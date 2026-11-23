import QtQuick

Item {
    id: root

    property bool previewConnecting: false
    property bool previewDisconnected: false

    visible: wifiState.available
    implicitWidth: wifiIcon.implicitWidth
    implicitHeight: wifiIcon.implicitHeight

    WifiState {
        id: wifiState
    }

    WifiIcon {
        id: wifiIcon

        anchors.fill: parent
        wifiOn: root.previewConnecting
            || root.previewDisconnected
            || wifiState.wifiOn
        connected: !root.previewConnecting
            && !root.previewDisconnected
            && wifiState.connected
        connecting: root.previewConnecting
            || (!root.previewDisconnected && wifiState.connecting)
        signalStrength: wifiState.signalStrength
    }
}
