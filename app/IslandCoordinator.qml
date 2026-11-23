import QtQuick
import Quickshell

Scope {
    id: root

    enum IslandId {
        Status,
        ShortcutFeedback,
        ChargingFeedback
    }

    readonly property int defaultIsland: IslandCoordinator.Status
    property int activeIsland: defaultIsland
    property int temporaryReturnIsland: defaultIsland
    property real chargingPercentage: 0
    property int workspaceFeedbackRevision: 0

    function showTemporary(island: int, duration: int): void {
        if (activeIsland !== island)
            temporaryReturnIsland = activeIsland;

        activeIsland = island;
        resetTimer.interval = duration;
        resetTimer.restart();
    }

    function showChargingFeedback(percentage: real): void {
        chargingPercentage = percentage;
        showTemporary(IslandCoordinator.ChargingFeedback, 2400);
    }

    function requestWorkspaceFeedback(): void {
        workspaceFeedbackRevision += 1;
    }

    function toggle(island: int): void {
        resetTimer.stop();
        activeIsland = activeIsland === island ? defaultIsland : island;
    }

    function restoreDefault(): void {
        activeIsland = defaultIsland;
    }

    Timer {
        id: resetTimer

        onTriggered: root.activeIsland = root.temporaryReturnIsland
    }
}
