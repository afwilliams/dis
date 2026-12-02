import Quickshell
import qs.features.chargingFeedback
import qs.features.notificationCenter
import qs.features.notificationFeedback
import qs.features.notificationPreview
import qs.features.shortcutFeedback
import qs.features.workspaceFeedback
import qs.ui.island

ShellRoot {
    id: root

    IslandCoordinator {
        id: islandCoordinator
    }

    NotificationPreferences {
        id: notificationPreferences
    }

    ShortcutFeedbackIpc {
        onToggleRequested: islandCoordinator.toggle(
            IslandCoordinator.ShortcutFeedback
        )
    }

    WorkspaceFeedbackIpc {
        onShowRequested: islandCoordinator.requestWorkspaceFeedback()
    }

    NotificationFeedbackIpc {
        onTriggerRequested: {
            if (!notificationState.dnd)
                islandCoordinator.requestNotificationFeedback();
        }
        onNotificationReceived: payload => {
            notificationStore.receive(payload);

            if (!notificationState.dnd) {
                islandCoordinator.requestNotificationFeedback();
                notificationPreviewController.request(payload);
            }
        }
    }

    NotificationStore {
        id: notificationStore
    }

    NotificationCenterIpc {
        onToggleRequested: {
            islandCoordinator.toggle(IslandCoordinator.NotificationCenter);
        }
    }

    NotificationState {
        id: notificationState

        onStateUpdated: count => notificationStore.reconcileCount(count)
    }

    NotificationPreviewController {
        id: notificationPreviewController

        blocked: islandCoordinator.activeIsland
            === IslandCoordinator.ChargingFeedback
            || islandCoordinator.activeIsland
                === IslandCoordinator.ShortcutFeedback
        notificationCenterOpen: islandCoordinator.activeIsland
            === IslandCoordinator.NotificationCenter
        doNotDisturb: notificationState.dnd
        vibrateOnly: notificationPreferences.vibrateOnly

        onListRequested: {
            islandCoordinator.show(IslandCoordinator.NotificationCenter);
        }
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
            onDismissRequested: islandCoordinator.closeNotificationCenter()
            islandComponent: IslandRouter {
                activeIsland: islandCoordinator.activeIsland
                chargingPercentage: islandCoordinator.chargingPercentage
                notificationCount: notificationState.count
                notificationFeedbackRevision: islandCoordinator.notificationFeedbackRevision
                notificationModel: notificationStore.model
                notificationVibrateOnly: notificationPreferences.vibrateOnly
                notificationPreviewActive: notificationPreviewController.active
                notificationPreview: notificationPreviewController.notification
                workspaceFeedbackRevision: islandCoordinator.workspaceFeedbackRevision
                screen: modelData

                onNotificationToggleRequested: {
                    islandCoordinator.toggle(
                        IslandCoordinator.NotificationCenter
                    );
                }
                onNotificationCloseRequested: {
                    islandCoordinator.restoreDefault();
                }
                onNotificationDismissRequested: notificationId => {
                    notificationStore.dismiss(notificationId);
                }
                onNotificationClearRequested: {
                    notificationStore.clearAll();
                    islandCoordinator.restoreDefault();
                }
                onNotificationVibrateOnlyToggled: checked => {
                    notificationPreferences.vibrateOnly = checked;
                }
                onNotificationPreviewCloseRequested: {
                    notificationPreviewController.close();
                }
                onNotificationPreviewListRequested: {
                    notificationPreviewController.openList();
                }
                onWorkspaceChanged: {
                    islandCoordinator.closeNotificationCenter();
                }
            }
        }
    }
}
