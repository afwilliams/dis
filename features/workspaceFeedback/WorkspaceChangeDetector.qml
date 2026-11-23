import QtQml
import Quickshell.Hyprland

QtObject {
    id: root

    required property var screen

    property bool detectionEnabled: true
    property bool initialized: false
    property int previousWorkspaceId: 0

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property var workspace: monitor ? monitor.activeWorkspace : null
    readonly property int workspaceId: workspace ? workspace.id : 0

    signal changeDetected()

    function synchronize(): void {
        if (!workspace)
            return;

        if (!initialized) {
            previousWorkspaceId = workspaceId;
            initialized = true;
            return;
        }

        if (workspaceId === previousWorkspaceId)
            return;

        previousWorkspaceId = workspaceId;

        if (detectionEnabled)
            changeDetected();
    }

    onWorkspaceIdChanged: Qt.callLater(synchronize)
    Component.onCompleted: Qt.callLater(synchronize)
}
