import QtQuick
import Quickshell.Hyprland
import qs.features.chargingFeedback
import qs.features.minimalStatus
import qs.features.notificationCenter
import qs.features.notificationPreview
import qs.features.shortcutFeedback
import qs.features.status
import qs.features.workspaceFeedback
import qs.ui.island

IslandTransition {
    id: root

    required property int activeIsland
    required property real chargingPercentage
    required property int notificationCount
    required property int notificationFeedbackRevision
    required property var notificationModel
    required property bool notificationVibrateOnly
    required property bool notificationPreviewActive
    required property var notificationPreview
    required property int workspaceFeedbackRevision
    required property var screen

    signal notificationToggleRequested()
    signal notificationCloseRequested()
    signal notificationDismissRequested(int notificationId)
    signal notificationClearRequested()
    signal notificationVibrateOnlyToggled(bool checked)
    signal notificationPreviewCloseRequested()
    signal notificationPreviewListRequested()
    signal workspaceChanged()

    readonly property var monitor: Hyprland.monitorFor(screen)

    targetComponent: {
        if (activeIsland === IslandCoordinator.ChargingFeedback)
            return chargingFeedbackComponent;

        if (activeIsland === IslandCoordinator.ShortcutFeedback)
            return shortcutFeedbackComponent;

        if (activeIsland === IslandCoordinator.NotificationCenter
                && monitor
                && monitor.focused)
            return notificationCenterComponent;

        if (notificationPreviewActive
                && monitor
                && monitor.focused)
            return notificationPreviewComponent;

        if (workspaceFeedback.active)
            return workspaceFeedbackComponent;

        return minimalStatusComponent;
    }

    WorkspaceFeedbackController {
        id: workspaceFeedback

        screen: root.screen
        feedbackEnabled: root.activeIsland === IslandCoordinator.Status
        automaticFeedbackEnabled: false
        manualRequestRevision: root.workspaceFeedbackRevision

        onWorkspaceChanged: root.workspaceChanged()
    }

    Component {
        id: statusComponent

        StatusIsland {
            screen: root.screen
        }
    }

    Component {
        id: minimalStatusComponent

        MinimalStatusIsland {
            notificationCount: root.notificationCount
            notificationFeedbackRevision: root.notificationFeedbackRevision
            screen: root.screen

            onNotificationToggleRequested: root.notificationToggleRequested()
        }
    }

    Component {
        id: notificationCenterComponent

        NotificationCenterIsland {
            notificationModel: root.notificationModel
            pendingCount: root.notificationCount
            vibrateOnly: root.notificationVibrateOnly

            onCloseRequested: root.notificationCloseRequested()
            onDismissRequested: notificationId => {
                root.notificationDismissRequested(notificationId);
            }
            onClearRequested: root.notificationClearRequested()
            onVibrateOnlyToggled: checked => {
                root.notificationVibrateOnlyToggled(checked);
            }
        }
    }

    Component {
        id: notificationPreviewComponent

        NotificationPreviewIsland {
            notification: root.notificationPreview

            onCloseRequested: root.notificationPreviewCloseRequested()
            onListRequested: root.notificationPreviewListRequested()
        }
    }

    Component {
        id: shortcutFeedbackComponent

        ShortcutFeedbackIsland {}
    }

    Component {
        id: chargingFeedbackComponent

        ChargingFeedbackIsland {
            percentage: root.chargingPercentage
        }
    }

    Component {
        id: workspaceFeedbackComponent

        WorkspaceFeedbackIsland {
            screen: root.screen
            revision: workspaceFeedback.revision
        }
    }
}
