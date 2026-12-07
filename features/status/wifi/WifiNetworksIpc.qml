import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "wifiNetworks"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
