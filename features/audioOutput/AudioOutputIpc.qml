import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "audioOutput"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
