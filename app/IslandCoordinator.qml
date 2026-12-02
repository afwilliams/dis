import QtQuick
import Quickshell

Scope {
    id: root

    enum IslandId {
        Status,
        ShortcutFeedback,
        ChargingFeedback,
        NotificationCenter
    }

    readonly property int defaultIsland: IslandCoordinator.Status
    property int activeIsland: defaultIsland
    property int temporaryReturnIsland: defaultIsland
    property real chargingPercentage: 0
    property int workspaceFeedbackRevision: 0
    property int notificationFeedbackRevision: 0

    function showTemporary(island: int, duration: int): void {
        if (activeIsland !== island) {
            temporaryReturnIsland = activeIsland
                === IslandCoordinator.NotificationCenter
                ? defaultIsland
                : activeIsland;
        }

        activeIsland = island;
        resetTimer.interval = duration;
        resetTimer.restart();
    }

    function showChargingFeedback(percentage: real): void {
        chargingPercentage = percentage;
        showTemporary(IslandCoordinator.ChargingFeedback, 2400);
    }

    function requestWorkspaceFeedback(): void {
        closeNotificationCenter();
        workspaceFeedbackRevision += 1;
    }

    function requestNotificationFeedback(): void {
        notificationFeedbackRevision += 1;
    }

    function toggle(island: int): void {
        resetTimer.stop();
        activeIsland = activeIsland === island ? defaultIsland : island;
    }

    function show(island: int): void {
        resetTimer.stop();
        activeIsland = island;
    }

    function restoreDefault(): void {
        activeIsland = defaultIsland;
    }

    function closeNotificationCenter(): void {
        if (activeIsland !== IslandCoordinator.NotificationCenter)
            return;

        resetTimer.stop();
        activeIsland = defaultIsland;
        temporaryReturnIsland = defaultIsland;
    }

    Timer {
        id: resetTimer

        onTriggered: root.activeIsland = root.temporaryReturnIsland
    }
}
