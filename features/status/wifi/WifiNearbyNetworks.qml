import QtQml
import Quickshell.Io

WifiState {
    id: root

    required property bool active

    readonly property bool canRescan: active && available && wifiOn
        && !rescanProcess.running && !rescanCooldown.running
    property bool rescanFailed: false

    readonly property var nearbyNetworks: {
        if (!wifiOn || !wifiDevice)
            return [];

        const nearby = [];

        for (const network of wifiDevice.networks.values) {
            if (!network.connected && network.signalStrength > 0)
                nearby.push(network);
        }

        nearby.sort((left, right) => right.signalStrength - left.signalStrength
            || left.name.localeCompare(right.name));
        return nearby;
    }

    function rescan(): void {
        if (!canRescan)
            return;

        rescanFailed = false;
        rescanProcess.command = [
            "nmcli", "--wait", "5", "device", "wifi", "rescan",
            "ifname", wifiDevice.name
        ];
        rescanProcess.running = true;
        rescanCooldown.restart();
    }

    property Process rescanProcess: Process {
        onExited: (exitCode, exitStatus) => {
            root.rescanFailed = exitCode !== 0 || exitStatus !== 0;
        }
    }

    property Timer rescanCooldown: Timer {
        interval: 3000
    }

    property Binding scanner: Binding {
        target: root.wifiDevice
        property: "scannerEnabled"
        value: true
        when: root.active && root.available && root.wifiOn
    }
}
