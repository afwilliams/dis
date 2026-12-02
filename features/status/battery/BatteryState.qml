import QtQml
import Quickshell.Services.UPower

QtObject {
    readonly property var device: UPower.displayDevice
    readonly property bool available: device.ready && device.isPresent
    readonly property real percentage: device.ready
        ? Math.max(0, Math.min(100, device.percentage * 100))
        : 0
    readonly property bool charging: device.ready
        && device.state === UPowerDeviceState.Charging
    readonly property bool powerConnected: device.ready
        && (device.state === UPowerDeviceState.Charging
            || device.state === UPowerDeviceState.PendingCharge
            || device.state === UPowerDeviceState.FullyCharged)
}
