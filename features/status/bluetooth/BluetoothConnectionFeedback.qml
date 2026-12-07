import QtQml
import Quickshell.Bluetooth

QtObject {
    id: root

    signal deviceConnected(var devices)

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connectedDevicePaths: {
        const paths = [];
        for (const device of Bluetooth.devices.values) {
            if (device.connected)
                paths.push(device.dbusPath);
        }
        return paths;
    }

    property bool initialized: false
    property var knownConnectedDevicePaths: []
    property var pendingDevices: []

    function synchronize(paths): void {
        const nextPaths = Array.from(paths);
        const previousPaths = new Set(knownConnectedDevicePaths);
        const newPaths = nextPaths.filter(path => !previousPaths.has(path));

        knownConnectedDevicePaths = nextPaths;
        if (initialized && newPaths.length > 0) {
            const devices = Bluetooth.devices.values
                .filter(device => newPaths.includes(device.dbusPath))
                .map(device => ({
                    name: device.name || device.deviceName || "Dispositivo Bluetooth",
                    icon: device.icon
                }));
            if (devices.length > 0) {
                pendingDevices = pendingDevices.concat(devices);
                connectionBatch.start();
            }
        }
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
            const devices = root.pendingDevices;
            root.pendingDevices = [];
            root.deviceConnected(devices);
        }
    }
}
