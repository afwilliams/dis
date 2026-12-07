import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "bluetoothDevices"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
