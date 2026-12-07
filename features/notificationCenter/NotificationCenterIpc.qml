import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()
    signal toggleDoNotDisturbRequested()

    IpcHandler {
        target: "notificationCenter"

        function toggle(): void {
            root.toggleRequested();
        }

        function toggleDoNotDisturb(): void {
            root.toggleDoNotDisturbRequested();
        }
    }
}
