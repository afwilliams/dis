import QtQml
import Quickshell.Bluetooth

QtObject {
    id: root

    signal deviceConnected(var devices)

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connectedDevices: Bluetooth.devices.values.filter(device => device.connected)
    readonly property var connectedDevicePaths: connectedDevices.map(device => device.dbusPath)

    property bool initialized: false
    property var knownConnectedDevicePaths: []
    property var pendingDevicePaths: []

    function synchronize(paths): void {
        const nextPaths = Array.from(paths);
        const previousPaths = new Set(knownConnectedDevicePaths);

        knownConnectedDevicePaths = nextPaths;
        if (!initialized)
            return;

        const newPaths = nextPaths.filter(path => !previousPaths.has(path));
        if (newPaths.length === 0)
            return;

        pendingDevicePaths = pendingDevicePaths.concat(newPaths);
        connectionBatch.start();
    }

    onConnectedDevicePathsChanged: {
        synchronize(connectedDevicePaths);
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
            root.knownConnectedDevicePaths = root.connectedDevicePaths;
            root.initialized = true;
        }
    }

    property Timer connectionBatch: Timer {
        interval: 200
        onTriggered: {
            const paths = new Set(root.pendingDevicePaths);
            root.pendingDevicePaths = [];
            const devices = root.connectedDevices.filter(device => paths.has(device.dbusPath));
            if (devices.length > 0)
                root.deviceConnected(devices);
        }
    }
}
