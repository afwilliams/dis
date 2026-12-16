import QtQuick
import Quickshell
import qs.features.applicationLauncher
import qs.features.audioOutput
import qs.features.brightnessFeedback
import qs.features.calendar
import qs.features.keyboardShortcuts
import qs.features.mediaPlayback
import qs.features.microphoneFeedback
import qs.features.notificationCenter
import qs.features.notificationFeedback
import qs.features.notificationPreview
import qs.features.session
import qs.features.status.bluetooth
import qs.features.status.wifi
import qs.features.volumeFeedback
import qs.features.workspaceFeedback
import qs.ui.island

ShellRoot {
    id: root

    property real startupProgress: 0

    PersistentProperties {
        reloadableId: "islandStartup"
        property bool started: false

        onLoaded: {
            if (started) {
                root.startupProgress = 1;
            } else {
                started = true;
                startupAnimation.start();
            }
        }
    }

    NumberAnimation {
        id: startupAnimation

        target: root
        property: "startupProgress"
        from: 0
        to: 1
        duration: 360
        easing.type: Easing.OutBack
        easing.overshoot: 1.35
    }

    IslandCoordinator {
        id: islandCoordinator
    }

    NotificationPreferences {
        id: notificationPreferences
    }

    WorkspaceFeedbackIpc {
        onShowRequested: islandCoordinator.requestWorkspaceFeedback()
    }

    NotificationFeedbackIpc {
        onTriggerRequested: islandCoordinator.requestNotificationFeedback()
    }

    Loader {
        id: notificationSound

        source: "../features/notificationFeedback/NotificationSound.qml"
    }

    NotificationStore {
        id: notificationStore

        onReceived: payload => {
            notificationSound.item?.play();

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

    AudioOutputIpc {
        onToggleRequested: islandCoordinator.toggle(IslandCoordinator.AudioOutput)
    }

    ApplicationLauncherIpc {
        onToggleRequested: islandCoordinator.toggle(IslandCoordinator.ApplicationLauncher)
    }

    CalendarIpc {
        onToggleRequested: islandCoordinator.toggle(IslandCoordinator.Calendar)
    }

    MediaPlaybackController {
        id: mediaPlaybackController

        outputMuted: volumeFeedbackController.muted
        outputVolumePercent: volumeFeedbackController.volumePercent
    }

    SessionIpc {
        onToggleRequested: islandCoordinator.toggle(IslandCoordinator.Session)
    }

    KeyboardShortcutsIpc {
        onToggleRequested: islandCoordinator.toggle(IslandCoordinator.KeyboardShortcuts)
    }

    Loader {
        id: bluetoothConnectionSound

        source: "../features/status/bluetooth/BluetoothConnectionSound.qml"
    }

    BluetoothConnectionFeedback {
        onDeviceConnected: devices => {
            bluetoothConnectionSound.item?.request(devices);

            if (!islandCoordinator.panelOpen)
                islandCoordinator.requestBluetoothFeedback();
        }
        onDeviceDisconnected: addresses => bluetoothConnectionSound.item?.requestDisconnect(addresses)
    }

    WifiConnection {
        id: wifiConnectionController
    }

    NotificationPreviewController {
        id: notificationPreviewController

        panelOpen: islandCoordinator.panelOpen
        doNotDisturb: notificationPreferences.doNotDisturb

        onListRequested: {
            islandCoordinator.show(IslandCoordinator.NotificationCenter);
        }
    }

    VolumeFeedbackController {
        id: volumeFeedbackController

        suppressed: islandCoordinator.panelOpen || notificationPreviewController.active
                onActiveChanged: {
            if (active) {
                brightnessFeedbackController.dismiss();
                microphoneFeedbackController.dismiss();
            }
                }
    }

    BrightnessFeedbackController {
        id: brightnessFeedbackController

        suppressed: islandCoordinator.panelOpen || notificationPreviewController.active
        onActiveChanged: {
            if (active) {
                volumeFeedbackController.dismiss();
                microphoneFeedbackController.dismiss();
            }
        }
    }

    MicrophoneFeedbackController {
        id: microphoneFeedbackController

        suppressed: islandCoordinator.panelOpen || notificationPreviewController.active
        onActiveChanged: {
            if (active) {
                volumeFeedbackController.dismiss();
                brightnessFeedbackController.dismiss();
            }
        }
    }

    Variants {
        model: Quickshell.screens

        IslandWindow {
            required property var modelData

            screen: modelData
            startupProgress: root.startupProgress
            onDismissRequested: islandCoordinator.closePanel()
            islandComponent: IslandRouter {
                activeIsland: islandCoordinator.activeIsland
                bluetoothFeedbackRevision: islandCoordinator.bluetoothFeedbackRevision
                brightnessFeedback: brightnessFeedbackController
                microphoneFeedback: microphoneFeedbackController
                mediaPlayback: mediaPlaybackController
                notificationCount: notificationStore.count
                notificationFeedbackRevision: islandCoordinator.notificationFeedbackRevision
                notificationModel: notificationStore.model
                notificationDoNotDisturb: notificationPreferences.doNotDisturb
                notificationPreviewActive: notificationPreviewController.active
                notificationPreview: notificationPreviewController.notification
                volumeFeedback: volumeFeedbackController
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
                onAudioOutputCloseRequested: {
                    if (islandCoordinator.activeIsland
                            === IslandCoordinator.AudioOutput)
                        islandCoordinator.closePanel();
                }
                onApplicationLauncherCloseRequested: {
                    if (islandCoordinator.activeIsland
                            === IslandCoordinator.ApplicationLauncher)
                        islandCoordinator.closePanel();
                }
                onCalendarOpenRequested: {
                    islandCoordinator.show(IslandCoordinator.Calendar);
                }
                onMediaPlaybackOpenRequested: {
                    islandCoordinator.show(IslandCoordinator.MediaPlayback);
                }
                onMediaPlaybackCloseRequested: {
                    if (islandCoordinator.activeIsland
                            === IslandCoordinator.MediaPlayback)
                        islandCoordinator.closePanel();
                }
                onSessionLockRequested: {
                    islandCoordinator.closePanel();
                    Quickshell.execDetached(["hyprlock"]);
                }
                onSessionSuspendRequested: {
                    islandCoordinator.closePanel();
                    Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/dis-suspend")]);
                }
                onSessionEndRequested: action => {
                    islandCoordinator.closePanel();
                    switch (action) {
                    case "logout":
                        Quickshell.execDetached(["sh", "-c",
                            "if command -v hyprshutdown >/dev/null; then exec hyprshutdown; fi; exec hyprctl dispatch 'hl.dsp.exit()'"]);
                        break;
                    case "reboot":
                        Quickshell.execDetached(["systemctl", "reboot"]);
                        break;
                    case "poweroff":
                        Quickshell.execDetached(["systemctl", "poweroff"]);
                        break;
                    }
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
                    notificationPreviewController.close();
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
                    notificationPreviewController.close();
                    islandCoordinator.restoreDefault();
                }
            }
        }
    }
}
