import QtQuick
import Quickshell
import Quickshell.Hyprland

Scope {
    id: root

    required property var screen

    property bool feedbackEnabled: true
    property bool automaticFeedbackEnabled: false
    property bool active: false
    property int revision: 0
    property int duration: 1400
    property int manualRequestRevision: 0

    signal workspaceChanged()

    readonly property var monitor: Hyprland.monitorFor(screen)

    function showFeedback(): void {
        if (!feedbackEnabled)
            return;

        revision += 1;
        active = true;
        resetTimer.restart();
    }

    function dismiss(): void {
        resetTimer.stop();
        active = false;
    }

    onManualRequestRevisionChanged: {
        if (manualRequestRevision > 0 && monitor && monitor.focused)
            showFeedback();
    }

    onFeedbackEnabledChanged: {
        if (!feedbackEnabled)
            dismiss();
    }

    WorkspaceChangeDetector {
        screen: root.screen
        detectionEnabled: true

        onChangeDetected: {
            root.workspaceChanged();

            if (root.automaticFeedbackEnabled)
                root.showFeedback();
        }
    }

    Timer {
        id: resetTimer

        interval: root.duration
        onTriggered: root.active = false
    }
}
