import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal stateUpdated(int count)

    property int count: 0
    property bool dnd: false

    function updateState(data: string): void {
        try {
            const state = JSON.parse(data);

            if (typeof state.dnd === "boolean")
                dnd = state.dnd;

            if (typeof state.count === "number") {
                count = Math.max(0, state.count);
                stateUpdated(count);
            }
        } catch (error) {
            console.warn("Could not parse SwayNC state:", error);
        }
    }

    Process {
        id: subscription

        command: ["swaync-client", "--subscribe"]
        running: true

        stdout: SplitParser {
            onRead: data => root.updateState(data)
        }

        onExited: restartTimer.restart()
    }

    Timer {
        id: restartTimer

        interval: 1000
        onTriggered: subscription.running = true
    }
}
