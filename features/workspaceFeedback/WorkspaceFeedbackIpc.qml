import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal showRequested()

    IpcHandler {
        target: "workspaceFeedback"

        function trigger(): void {
            root.showRequested();
        }
    }
}
