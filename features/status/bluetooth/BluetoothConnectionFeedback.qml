import QtQml
import Quickshell.Bluetooth

QtObject {
    id: root

    signal deviceConnected(var devices)
    signal deviceDisconnected(var addresses)

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connectedDevices: Bluetooth.devices.values.filter(device => device.connected)
    readonly property var connectedAddresses: new Map(
        connectedDevices.map(device => [device.dbusPath, device.address])
    )

    property bool initialized: false
    property var knownConnectedAddresses: new Map()
    property var pendingDevicePaths: []
    property var pendingDisconnections: new Map()

    function synchronize(addresses): void {
        const previousAddresses = knownConnectedAddresses;

        knownConnectedAddresses = addresses;
        if (!initialized)
            return;

        const newPaths = Array.from(addresses.keys()).filter(path => !previousAddresses.has(path));
        for (const [path, address] of previousAddresses) {
            if (!addresses.has(path))
                pendingDisconnections.set(path, address);
        }

        pendingDevicePaths = pendingDevicePaths.concat(newPaths);
        if (newPaths.length > 0 || pendingDisconnections.size > 0)
            feedbackBatch.start();
    }

    onConnectedAddressesChanged: {
        synchronize(connectedAddresses);
        if (!initialized && adapter)
            initializationDelay.restart();
    }

    onAdapterChanged: {
        if (!initialized && adapter)
            initializationDelay.restart();
    }

    Component.onCompleted: {
        if (adapter)
            initializationDelay.start();
    }

    property Timer initializationDelay: Timer {
        interval: 500
        onTriggered: {
            root.knownConnectedAddresses = root.connectedAddresses;
            root.initialized = true;
        }
    }

    property Timer feedbackBatch: Timer {
        interval: 200
        onTriggered: {
            const paths = new Set(root.pendingDevicePaths);
            const disconnectedAddresses = [];
            for (const [path, address] of root.pendingDisconnections) {
                if (!root.connectedAddresses.has(path))
                    disconnectedAddresses.push(address);
            }
            root.pendingDevicePaths = [];
            root.pendingDisconnections.clear();

            const devices = root.connectedDevices.filter(device => paths.has(device.dbusPath));
            if (devices.length > 0)
                root.deviceConnected(devices);
            if (disconnectedAddresses.length > 0)
                root.deviceDisconnected(disconnectedAddresses);
        }
    }
}
