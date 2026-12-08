import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "session"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
