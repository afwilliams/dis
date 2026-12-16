import QtQuick
import Quickshell

Scope {
    id: root

    enum IslandId {
        Status,
        NotificationCenter,
        WifiNetworks,
        BluetoothDevices,
        AudioOutput,
        MediaPlayback,
        Session,
        KeyboardShortcuts,
        ApplicationLauncher,
        Calendar
    }

    readonly property int defaultIsland: IslandCoordinator.Status
    property int activeIsland: defaultIsland
    readonly property bool panelOpen: activeIsland
        === IslandCoordinator.NotificationCenter
        || activeIsland === IslandCoordinator.WifiNetworks
        || activeIsland === IslandCoordinator.BluetoothDevices
        || activeIsland === IslandCoordinator.AudioOutput
        || activeIsland === IslandCoordinator.MediaPlayback
        || activeIsland === IslandCoordinator.Session
        || activeIsland === IslandCoordinator.KeyboardShortcuts
        || activeIsland === IslandCoordinator.ApplicationLauncher
        || activeIsland === IslandCoordinator.Calendar
    property int workspaceFeedbackRevision: 0
    property int notificationFeedbackRevision: 0
    property int bluetoothFeedbackRevision: 0

    function requestWorkspaceFeedback(): void {
        closePanel();
        workspaceFeedbackRevision += 1;
    }

    function requestNotificationFeedback(): void {
        notificationFeedbackRevision += 1;
    }

    function requestBluetoothFeedback(): void {
        bluetoothFeedbackRevision += 1;
    }

    function toggle(island: int): void {
        activeIsland = activeIsland === island ? defaultIsland : island;
    }

    function show(island: int): void {
        activeIsland = island;
    }

    function restoreDefault(): void {
        activeIsland = defaultIsland;
    }

    function closePanel(): void {
        if (!panelOpen)
            return;

        restoreDefault();
    }
}
