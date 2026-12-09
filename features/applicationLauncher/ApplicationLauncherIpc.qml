import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "applicationLauncher"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
