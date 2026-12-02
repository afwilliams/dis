import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal triggerRequested()
    signal notificationReceived(string payload)

    IpcHandler {
        target: "notificationFeedback"

        function trigger(): void {
            root.triggerRequested();
        }

        function receive(payload: string): void {
            root.notificationReceived(payload);
        }
    }
}
