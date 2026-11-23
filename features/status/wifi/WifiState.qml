import QtQml
import Quickshell.Networking

QtObject {
    id: root

    readonly property var wifiDevice: findWifiDevice(
        Networking.devices.values
    )
    readonly property var connectedNetwork: findConnectedNetwork(
        wifiDevice ? wifiDevice.networks.values : []
    )

    readonly property bool available: wifiDevice !== null
    readonly property bool wifiOn: Networking.wifiEnabled
        && Networking.wifiHardwareEnabled
    readonly property bool connected: wifiOn
        && wifiDevice
        && wifiDevice.connected
        && connectedNetwork !== null
    readonly property bool connecting: wifiOn
        && wifiDevice
        && wifiDevice.state === ConnectionState.Connecting
    readonly property real signalStrength: connected
        ? connectedNetwork.signalStrength
        : 0

    function findWifiDevice(devices): var {
        for (const device of devices) {
            if (device.type === DeviceType.Wifi)
                return device;
        }

        return null;
    }

    function findConnectedNetwork(networks): var {
        for (const network of networks) {
            if (network.connected)
                return network;
        }

        return null;
    }
}
