import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal triggerRequested()

    IpcHandler {
        target: "notificationFeedback"

        function trigger(): void {
            root.triggerRequested();
        }

    }
}
