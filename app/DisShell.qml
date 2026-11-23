import Quickshell
import qs.features.chargingFeedback
import qs.features.shortcutFeedback
import qs.features.workspaceFeedback
import qs.ui.island

ShellRoot {
    IslandCoordinator {
        id: islandCoordinator
    }

    ShortcutFeedbackIpc {
        onToggleRequested: islandCoordinator.toggle(
            IslandCoordinator.ShortcutFeedback
        )
    }

    WorkspaceFeedbackIpc {
        onShowRequested: islandCoordinator.requestWorkspaceFeedback()
    }

    ChargingFeedbackController {
        onChargingStarted: percentage => {
            islandCoordinator.showChargingFeedback(percentage);
        }
    }

    Variants {
        model: Quickshell.screens

        IslandWindow {
            required property var modelData

            screen: modelData
            islandComponent: IslandRouter {
                activeIsland: islandCoordinator.activeIsland
                chargingPercentage: islandCoordinator.chargingPercentage
                workspaceFeedbackRevision: islandCoordinator.workspaceFeedbackRevision
                screen: modelData
            }
        }
    }
}
