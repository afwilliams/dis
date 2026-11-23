import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "island"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
