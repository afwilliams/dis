import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "calendar"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
