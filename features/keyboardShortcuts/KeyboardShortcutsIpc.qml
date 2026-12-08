import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal toggleRequested()

    IpcHandler {
        target: "keyboardShortcuts"

        function toggle(): void {
            root.toggleRequested();
        }
    }
}
