import Quickshell
import qs.features.notificationCenter
import qs.features.notificationFeedback
import qs.features.notificationPreview
import qs.features.shortcutFeedback
import qs.features.status.bluetooth
import qs.features.status.wifi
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
        onTriggerRequested: islandCoordinator.requestNotificationFeedback()
    }

    NotificationStore {
        id: notificationStore

        onReceived: payload => {
            if (notificationPreferences.doNotDisturb)
                islandCoordinator.requestNotificationFeedback();
            else
                notificationPreviewController.request(payload);
        }
        onRemoved: notificationId => notificationPreviewController.remove(notificationId)
    }

    NotificationCenterIpc {
        onToggleRequested: {
            islandCoordinator.toggle(IslandCoordinator.NotificationCenter);
        }
        onToggleDoNotDisturbRequested: {
            notificationPreferences.doNotDisturb = !notificationPreferences.doNotDisturb;
        }
    }

    WifiNetworksIpc {
        onToggleRequested: islandCoordinator.toggle(
            IslandCoordinator.WifiNetworks
        )
    }

    BluetoothDevicesIpc {
        onToggleRequested: islandCoordinator.toggle(
            IslandCoordinator.BluetoothDevices
        )
    }

    BluetoothConnectionFeedback {
        onDeviceConnected: devices => {
            const device = devices.length === 1 ? devices[0] : null;
            const iconName = device?.icon || "bluetooth";
            Quickshell.execDetached([
                "notify-send", "--app-name=Bluetooth",
                `--icon=${iconName}`,
                `--hint=string:x-dis-bluetooth-icon:${iconName}`,
                `--hint=string:x-dis-bluetooth-device:${device?.name ?? ""}`,
                "--",
                device ? "Dispositivo Bluetooth conectado" : "Dispositivos Bluetooth conectados",
                devices.map(connectedDevice => connectedDevice.name).join(", ")
            ]);
        }
    }

    WifiConnection {
        id: wifiConnectionController
    }

    NotificationPreviewController {
        id: notificationPreviewController

        blocked: islandCoordinator.activeIsland === IslandCoordinator.ShortcutFeedback
        panelOpen: islandCoordinator.panelOpen
        doNotDisturb: notificationPreferences.doNotDisturb

        onListRequested: {
            islandCoordinator.show(IslandCoordinator.NotificationCenter);
        }
    }

    Variants {
        model: Quickshell.screens

        IslandWindow {
            required property var modelData

            screen: modelData
            onDismissRequested: islandCoordinator.closePanel()
            islandComponent: IslandRouter {
                activeIsland: islandCoordinator.activeIsland
                notificationCount: notificationStore.count
                notificationFeedbackRevision: islandCoordinator.notificationFeedbackRevision
                notificationModel: notificationStore.model
                notificationDoNotDisturb: notificationPreferences.doNotDisturb
                notificationPreviewActive: notificationPreviewController.active
                notificationPreview: notificationPreviewController.notification
                wifiConnection: wifiConnectionController
                workspaceFeedbackRevision: islandCoordinator.workspaceFeedbackRevision
                screen: modelData

                onWifiOpenRequested: {
                    islandCoordinator.show(IslandCoordinator.WifiNetworks);
                }
                onWifiCloseRequested: {
                    if (islandCoordinator.activeIsland
                            === IslandCoordinator.WifiNetworks)
                        islandCoordinator.closePanel();
                }
                onBluetoothOpenRequested: {
                    islandCoordinator.show(IslandCoordinator.BluetoothDevices);
                }
                onBluetoothCloseRequested: {
                    if (islandCoordinator.activeIsland
                            === IslandCoordinator.BluetoothDevices)
                        islandCoordinator.closePanel();
                }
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
                onNotificationActionRequested: (notificationId, index) => {
                    notificationStore.invokeAction(notificationId, index);
                }
                onNotificationClearRequested: {
                    notificationStore.clearAll();
                    notificationPreviewController.dismiss();
                    islandCoordinator.restoreDefault();
                }
                onNotificationDoNotDisturbToggled: checked => {
                    notificationPreferences.doNotDisturb = checked;
                }
                onNotificationPreviewCloseRequested: {
                    notificationPreviewController.close();
                }
                onNotificationPreviewListRequested: {
                    notificationPreviewController.openList();
                }
                onWorkspaceChanged: {
                    islandCoordinator.closePanel();
                }
                onViewDismissRequested: {
                    notificationPreviewController.dismiss();
                    islandCoordinator.restoreDefault();
                }
            }
        }
    }
}
