import QtQuick
import qs.features.chargingFeedback
import qs.features.shortcutFeedback
import qs.features.status
import qs.features.workspaceFeedback
import qs.ui.island

IslandTransition {
    id: root

    required property int activeIsland
    required property real chargingPercentage
    required property int workspaceFeedbackRevision
    required property var screen

    targetComponent: {
        if (activeIsland === IslandCoordinator.ChargingFeedback)
            return chargingFeedbackComponent;

        if (activeIsland === IslandCoordinator.ShortcutFeedback)
            return shortcutFeedbackComponent;

        if (workspaceFeedback.active)
            return workspaceFeedbackComponent;

        return statusComponent;
    }

    WorkspaceFeedbackController {
        id: workspaceFeedback

        screen: root.screen
        feedbackEnabled: root.activeIsland === IslandCoordinator.Status
        manualRequestRevision: root.workspaceFeedbackRevision
    }

    Component {
        id: statusComponent

        StatusIsland {
            screen: root.screen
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
