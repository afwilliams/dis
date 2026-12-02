import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "notificationCenter"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
