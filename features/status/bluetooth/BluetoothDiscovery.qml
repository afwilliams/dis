import QtQml
import QtQml.Models
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import "BluetoothDeviceType.js" as BluetoothDeviceType

Scope {
    id: root

    required property bool active

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: adapter?.enabled ?? false
    property bool scanRequested: false
    property bool scanComplete: false
    readonly property string scanPath: active && enabled && scanRequested
        && !pausedForKeyboard
        ? adapter.dbusPath : ""
    readonly property string scanSession: scanPath.length ? `${scanRevision}:${scanPath}` : ""
    readonly property bool canReload: active && enabled && !reloadCooldown.running
    property int scanRevision: 0
    property bool failed: false
    property bool pausedForKeyboard: false
    property var connectedKeyboardPaths: []
    property var seenPaths: []
    readonly property alias devices: deviceModel
    readonly property var connectedDevices: {
        const connected = [];
        for (const device of Bluetooth.devices.values) {
            if (device.connected)
                connected.push(device);
        }
        return connected;
    }
    readonly property var connectedDeviceIdentities: connectedDevices.map(device => ({
        path: device.dbusPath,
        icon: device.icon
    }))

    readonly property var detectedDevices: {
        if (!enabled)
            return [];

        const devicesByPath = new Map();
        for (const device of adapter.devices.values) {
            if (!device.connected)
                devicesByPath.set(device.dbusPath, device);
        }

        return seenPaths.map(path => devicesByPath.get(path)).filter(device => !!device);
    }
    readonly property var sortedDetectedDevices: BluetoothDeviceType.sortDevices(detectedDevices)

    function synchronizeDevices(): void {
        const detectedPaths = new Set(sortedDetectedDevices.map(device => device.dbusPath));

        for (let index = deviceModel.count - 1; index >= 0; index--) {
            const path = deviceModel.get(index).path;
            if (!detectedPaths.has(path))
                deviceModel.remove(index);
        }

        for (let targetIndex = 0; targetIndex < sortedDetectedDevices.length; targetIndex++) {
            const device = sortedDetectedDevices[targetIndex];
            const targetPath = device.dbusPath;

            if (deviceModel.get(targetIndex)?.path === targetPath)
                continue;

            let currentIndex = -1;
            for (let index = targetIndex + 1; index < deviceModel.count; index++) {
                if (deviceModel.get(index).path === targetPath) {
                    currentIndex = index;
                    break;
                }
            }

            if (currentIndex >= 0) {
                deviceModel.move(currentIndex, targetIndex, 1);
            } else {
                deviceModel.insert(targetIndex, { path: targetPath });
            }
        }
    }

    function deviceForPath(path: string): var {
        for (const device of adapter?.devices.values ?? []) {
            if (device.dbusPath === path)
                return device;
        }
        return null;
    }

    function reload(): void {
        if (!canReload)
            return;

        reloadCooldown.restart();
        scanRevision += 1;
        pausedForKeyboard = false;
        scanComplete = false;
        scanRequested = true;
    }

    function updateKeyboardPresence(identities): void {
        const connectedPaths = new Set(identities.map(device => device.path));
        const keyboardDisconnected = connectedKeyboardPaths.some(path => !connectedPaths.has(path));
        connectedKeyboardPaths = identities.filter(device => device.icon === "input-keyboard")
            .map(device => device.path);

        if (keyboardDisconnected && scanSession.length > 0) {
            pausedForKeyboard = true;
            scanRequested = false;
            scanComplete = false;
        }
    }

    onActiveChanged: {
        if (active) {
            pausedForKeyboard = false;
            scanComplete = false;
            scanRequested = true;
        } else {
            scanRequested = false;
            scanComplete = false;
        }
    }

    onEnabledChanged: {
        scanComplete = false;
        scanRequested = enabled && active;

        if (enabled && active)
            pausedForKeyboard = false;
    }

    onConnectedDeviceIdentitiesChanged: updateKeyboardPresence(connectedDeviceIdentities)
    onSortedDetectedDevicesChanged: synchronizeDevices()

    onScanSessionChanged: {
        if (scanSession.length > 0) {
            seenPaths = [];
            failed = false;
        }
    }

    ListModel {
        id: deviceModel
    }

    Timer {
        id: reloadCooldown

        interval: 750
    }

    Timer {
        id: scanWindow

        interval: 10000
        running: root.scanSession.length > 0

        onTriggered: {
            root.scanComplete = true;
            root.scanRequested = false;
        }
    }

    Variants {
        model: root.scanSession.length > 0 ? [root.scanSession] : []

        Process {
            id: discovery

            required property string modelData
            readonly property string adapterPath: modelData.slice(modelData.indexOf(":") + 1)

            command: [
                "python3", Quickshell.shellPath("scripts/dis-bluetooth-discovery"),
                adapterPath
            ]
            running: true

            stdout: SplitParser {
                onRead: path => {
                    if (root.scanSession === discovery.modelData)
                        root.seenPaths = root.seenPaths.concat(path);
                }
            }

            onExited: {
                if (root.scanSession === modelData)
                    root.failed = true;
            }
        }
    }
}
