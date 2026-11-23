import QtQuick
import Quickshell
import qs.features.status.battery

Scope {
    id: root

    signal chargingStarted(real percentage)

    property bool initialized: false
    property bool previousCharging: false

    function syncChargingState(): void {
        if (!batteryState.available)
            return;

        if (!initialized) {
            initialized = true;
            previousCharging = batteryState.charging;
            return;
        }

        if (batteryState.charging && !previousCharging)
            chargingStarted(batteryState.percentage);

        previousCharging = batteryState.charging;
    }

    Component.onCompleted: Qt.callLater(syncChargingState)

    BatteryState {
        id: batteryState

        onAvailableChanged: Qt.callLater(root.syncChargingState)
        onChargingChanged: Qt.callLater(root.syncChargingState)
    }
}
