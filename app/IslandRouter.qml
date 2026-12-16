import QtQuick
import Quickshell.Hyprland
import qs.features.applicationLauncher
import qs.features.audioOutput
import qs.features.brightnessFeedback
import qs.features.calendar
import qs.features.keyboardShortcuts
import qs.features.mediaPlayback
import qs.features.minimalStatus
import qs.features.microphoneFeedback
import qs.features.notificationCenter
import qs.features.notificationPreview
import qs.features.session
import qs.features.status
import qs.features.status.bluetooth
import qs.features.status.wifi
import qs.features.volumeFeedback
import qs.features.workspaceFeedback
import qs.ui.island

IslandTransition {
    id: root

    required property int activeIsland
    required property int bluetoothFeedbackRevision
    required property BrightnessFeedbackController brightnessFeedback
    required property MicrophoneFeedbackController microphoneFeedback
    required property MediaPlaybackController mediaPlayback
    required property int notificationCount
    required property int notificationFeedbackRevision
    required property var notificationModel
    required property bool notificationDoNotDisturb
    required property bool notificationPreviewActive
    required property var notificationPreview
    required property VolumeFeedbackController volumeFeedback
    required property WifiConnection wifiConnection
    required property int workspaceFeedbackRevision
    required property var screen

    property var pendingMediaActivation: null

    signal wifiOpenRequested()
    signal wifiCloseRequested()
    signal bluetoothOpenRequested()
    signal bluetoothCloseRequested()
    signal audioOutputCloseRequested()
    signal applicationLauncherCloseRequested()
    signal calendarOpenRequested()
    signal mediaPlaybackOpenRequested()
    signal mediaPlaybackCloseRequested()
    signal sessionLockRequested()
    signal sessionSuspendRequested()
    signal sessionEndRequested(string action)
    signal notificationToggleRequested()
    signal notificationCloseRequested()
    signal notificationDismissRequested(int notificationId)
    signal notificationActionRequested(int notificationId, int index)
    signal notificationClearRequested()
    signal notificationDoNotDisturbToggled(bool checked)
    signal notificationPreviewCloseRequested()
    signal notificationPreviewListRequested()
    signal workspaceChanged()
    signal viewDismissRequested()

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property bool wifiPanelVisible: activeIsland
        === IslandCoordinator.WifiNetworks && !!monitor && monitor.focused
    readonly property bool bluetoothPanelVisible: activeIsland
        === IslandCoordinator.BluetoothDevices && !!monitor && monitor.focused
    readonly property bool audioOutputPanelVisible: activeIsland
        === IslandCoordinator.AudioOutput && !!monitor && monitor.focused
    readonly property bool mediaPlaybackPanelVisible: activeIsland
        === IslandCoordinator.MediaPlayback && !!monitor && monitor.focused
    readonly property bool sessionPanelVisible: activeIsland
        === IslandCoordinator.Session && !!monitor && monitor.focused
    readonly property bool keyboardShortcutsPanelVisible: activeIsland
        === IslandCoordinator.KeyboardShortcuts && !!monitor && monitor.focused
    readonly property bool applicationLauncherPanelVisible: activeIsland
        === IslandCoordinator.ApplicationLauncher && !!monitor && monitor.focused
    readonly property bool calendarPanelVisible: activeIsland
        === IslandCoordinator.Calendar && !!monitor && monitor.focused

    compactComponent: minimalStatusComponent
    onActiveIslandChanged: {
        if (activeIsland !== IslandCoordinator.Status)
            pendingMediaActivation = null;
    }
    onRequestsKeyboardFocusChanged: {
        // Release the panel's focus grab before focusing the player.
        if (!requestsKeyboardFocus && pendingMediaActivation) {
            const activate = pendingMediaActivation;
            pendingMediaActivation = null;
            Qt.callLater(activate);
        }
    }
    onPendingDismissRequested: {
        workspaceFeedback.dismiss();
        root.viewDismissRequested();
    }

    targetComponent: {
        if (wifiPanelVisible)
            return wifiNetworksComponent;

        if (bluetoothPanelVisible)
            return bluetoothDevicesComponent;

        if (audioOutputPanelVisible)
            return audioOutputComponent;

        if (mediaPlaybackPanelVisible)
            return mediaPanelComponent;

        if (sessionPanelVisible)
            return sessionComponent;

        if (keyboardShortcutsPanelVisible)
            return keyboardShortcutsComponent;

        if (applicationLauncherPanelVisible)
            return applicationLauncherComponent;

        if (calendarPanelVisible)
            return calendarComponent;

        if (activeIsland === IslandCoordinator.NotificationCenter
                && monitor
                && monitor.focused)
            return notificationCenterComponent;

        if (notificationPreviewActive
                && monitor
                && monitor.focused)
            return notificationPreviewComponent;

        if (workspaceFeedback?.active ?? false)
            return workspaceFeedbackComponent;

        if ((volumeFeedback?.active ?? false) && monitor && monitor.focused)
            return volumeFeedbackComponent;

        if ((brightnessFeedback?.active ?? false) && monitor && monitor.focused)
            return brightnessFeedbackComponent;

        if ((microphoneFeedback?.active ?? false) && monitor && monitor.focused)
            return microphoneFeedbackComponent;

        return compactComponent;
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
            bluetoothFeedbackRevision: root.bluetoothFeedbackRevision
            notificationCount: root.notificationCount
            notificationFeedbackRevision: root.notificationFeedbackRevision
            mediaPlayback: root.mediaPlayback
            screen: root.screen

            onWifiOpenRequested: root.wifiOpenRequested()
            onBluetoothOpenRequested: root.bluetoothOpenRequested()
            onCalendarOpenRequested: root.calendarOpenRequested()
            onMediaOpenRequested: root.mediaPlaybackOpenRequested()
            onNotificationToggleRequested: root.notificationToggleRequested()
        }
    }

    Component {
        id: wifiNetworksComponent

        WifiNetworksIsland {
            active: root.wifiPanelVisible
            connection: root.wifiConnection
            onCloseRequested: root.wifiCloseRequested()
        }
    }

    Component {
        id: bluetoothDevicesComponent

        BluetoothDevicesIsland {
            active: root.bluetoothPanelVisible
            onCloseRequested: root.bluetoothCloseRequested()
        }
    }

    Component {
        id: audioOutputComponent

        AudioOutputIsland {
            active: root.audioOutputPanelVisible
            volumeFeedback: root.volumeFeedback
            onCloseRequested: root.audioOutputCloseRequested()
        }
    }

    Component {
        id: mediaPanelComponent

        MediaIsland {
            active: root.mediaPlaybackPanelVisible
            controller: root.mediaPlayback
            onCloseRequested: root.mediaPlaybackCloseRequested()
            onPlayerActivationRequested: (player, window) => {
                root.pendingMediaActivation = () => {
                    if (player?.canRaise)
                        player.raise();
                    else
                        window?.activate();
                };
                root.mediaPlaybackCloseRequested();
            }
        }
    }

    Component {
        id: sessionComponent

        SessionIsland {
            active: root.sessionPanelVisible
            onLockRequested: root.sessionLockRequested()
            onSuspendRequested: root.sessionSuspendRequested()
            onEndSessionRequested: action => root.sessionEndRequested(action)
        }
    }

    Component {
        id: keyboardShortcutsComponent

        KeyboardShortcutsIsland {
            active: root.keyboardShortcutsPanelVisible
        }
    }

    Component {
        id: applicationLauncherComponent

        ApplicationLauncherIsland {
            active: root.applicationLauncherPanelVisible
            onCloseRequested: root.applicationLauncherCloseRequested()
        }
    }

    Component {
        id: calendarComponent

        CalendarIsland {
            active: root.calendarPanelVisible
        }
    }

    Component {
        id: notificationCenterComponent

        NotificationCenterIsland {
            notificationModel: root.notificationModel
            pendingCount: root.notificationCount
            doNotDisturb: root.notificationDoNotDisturb

            onCloseRequested: root.notificationCloseRequested()
            onDismissRequested: notificationId => {
                root.notificationDismissRequested(notificationId);
            }
            onActionRequested: (notificationId, index) => {
                root.notificationActionRequested(notificationId, index);
            }
            onClearRequested: root.notificationClearRequested()
            onDoNotDisturbToggled: checked => {
                root.notificationDoNotDisturbToggled(checked);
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
        id: volumeFeedbackComponent

        VolumeFeedbackIsland {
            volumePercent: root.volumeFeedback.volumePercent
            muted: root.volumeFeedback.muted
        }
    }

    Component {
        id: brightnessFeedbackComponent

        BrightnessFeedbackIsland {
            brightnessPercent: root.brightnessFeedback.brightnessPercent
        }
    }

    Component {
        id: microphoneFeedbackComponent

        MicrophoneFeedbackIsland {
            muted: root.microphoneFeedback.muted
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
