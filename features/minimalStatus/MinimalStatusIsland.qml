import QtQuick
import Quickshell.Bluetooth
import qs.features.mediaPlayback
import qs.features.notificationFeedback
import qs.features.status.battery
import qs.features.status.bluetooth
import qs.features.workspaceContext
import qs.ui.island

IslandSurface {
    id: root

    required property var screen
    required property int bluetoothFeedbackRevision
    required property int notificationCount
    required property int notificationFeedbackRevision
    required property MediaPlaybackController mediaPlayback

    signal wifiOpenRequested()
    signal bluetoothOpenRequested()
    signal calendarOpenRequested()
    signal mediaOpenRequested()
    signal notificationToggleRequested()

    property bool previewCriticalBattery: false
    property real bluetoothFlashOpacity: 0
    property real criticalPulseOpacity: 0.05
    property real batteryReveal: 0
    property bool batteryRevealInitialized: false

    readonly property int indicatorSpacing: 6
    readonly property bool bluetoothEnabled: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property bool bluetoothConnected: {
        for (const device of Bluetooth.devices.values) {
            if (device.connected)
                return true;
        }

        return false;
    }
    readonly property bool batteryCritical: previewCriticalBattery
        || (batteryState.available
            && !batteryState.powerConnected
            && batteryState.percentage <= 20)
    readonly property bool batteryVisible: batteryCritical
        || batteryState.powerConnected
    readonly property real displayedBatteryPercentage: previewCriticalBattery
        ? 15
        : batteryState.percentage
    readonly property real requiredContentWidth: {
        const content = contentItem;
        const clockWidth = content?.clockWidth ?? 0;
        const mediaIndicatorWidth = content?.mediaIndicatorWidth ?? 0;
        const centerGap = 20;
        const rightGroup = content?.indicatorGroupWidth ?? 0;
        const leftWorkspace = content?.workspaceLabelWidth ?? 16;
        const mediaStretch = mediaIndicatorWidth > 0 ? indicatorSpacing * 2 : 0;
        const minimumWidth = (batteryVisible ? 234 : 220) + mediaStretch
            - 2 * contentHorizontalPadding;

        return Math.max(
            minimumWidth,
            2 * (rightGroup + clockWidth / 2 + centerGap + mediaIndicatorWidth),
            2 * (leftWorkspace + clockWidth / 2 + centerGap)
        );
    }

    implicitWidth: requiredContentWidth + 2 * contentHorizontalPadding
    implicitHeight: 30
    contentPadding: 9
    contentHorizontalPadding: 9
    cornerRadius: 12
    transform: Translate {
        x: notificationShake.offset
    }

    onBluetoothFeedbackRevisionChanged: {
        if (bluetoothFeedbackRevision > 0 && notificationShake?.canTrigger)
            bluetoothFlash.restart();
    }

    onBatteryVisibleChanged: {
        if (batteryRevealInitialized)
            batteryReveal = batteryVisible ? 1 : 0;
    }

    Component.onCompleted: {
        batteryRevealInitialized = true;
        Qt.callLater(() => {
            batteryReveal = batteryVisible ? 1 : 0;
        });
    }

    Behavior on batteryReveal {
        NumberAnimation {
            duration: 250
            easing.type: Easing.OutCubic
        }
    }

    BatteryState {
        id: batteryState
    }

    NotificationShake {
        id: notificationShake

        revision: root.notificationFeedbackRevision
        screen: root.screen
    }

    NumberAnimation {
        id: bluetoothFlash

        target: root
        property: "bluetoothFlashOpacity"
        from: 1
        to: 0
        duration: 500
        easing.type: Easing.OutQuad
    }

    contentComponent: Item {
        readonly property real indicatorGroupWidth: indicatorGroup.implicitWidth
        readonly property real workspaceLabelWidth: workspaceLabel.implicitWidth
        readonly property real clockWidth: clockDisplay.implicitWidth
        readonly property real mediaIndicatorWidth: mediaIndicator.visible
            ? root.indicatorSpacing + mediaIndicator.implicitWidth : 0

        WorkspaceContextState {
            id: workspaceState

            screen: root.screen
        }

        AnimatedWorkspaceLabel {
            id: workspaceLabel

            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
            }

            width: implicitWidth
            height: implicitHeight
            label: workspaceState.label
        }

        MinimalClockDisplay {
            id: clockDisplay

            anchors.centerIn: parent
            onClicked: root.calendarOpenRequested()
        }

        MediaPlaybackIndicator {
            id: mediaIndicator

            anchors {
                left: clockDisplay.right
                leftMargin: root.indicatorSpacing
                verticalCenter: clockDisplay.verticalCenter
            }

            width: implicitWidth
            height: implicitHeight
            controller: root.mediaPlayback
            onClicked: root.mediaOpenRequested()
        }

        Row {
            id: indicatorGroup

            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            spacing: 0

            MinimalWifiIndicator {
                id: wifiIndicator

                anchors.verticalCenter: parent.verticalCenter
                width: implicitWidth
                height: implicitHeight

                onClicked: root.wifiOpenRequested()
            }

            Item {
                visible: wifiIndicator.visible
                width: root.indicatorSpacing
                height: 1
            }

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: bluetoothIcon.implicitWidth
                height: bluetoothIcon.implicitHeight

                Rectangle {
                    anchors.centerIn: parent
                    width: 22
                    height: width
                    radius: width / 2
                    color: "#403dafff"
                    border.color: "#8adfff"
                    border.width: 1
                    opacity: root.bluetoothFlashOpacity
                    visible: opacity > 0
                    scale: 1 - 0.25 * root.bluetoothFlashOpacity
                }

                BluetoothIcon {
                    id: bluetoothIcon

                    anchors.centerIn: parent
                    width: implicitWidth
                    height: implicitHeight
                    scale: 1 + 0.3 * root.bluetoothFlashOpacity
                    poweredOff: !root.bluetoothEnabled
                    bluetoothColor: {
                        const baseColor = root.bluetoothEnabled && root.bluetoothConnected
                            ? "#7194c7" : "#9a9a9a";
                        return Qt.tint(baseColor, Qt.rgba(0.69, 0.90, 1, root.bluetoothFlashOpacity));
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.topMargin: -4
                    anchors.bottomMargin: -4
                    anchors.leftMargin: -3
                    anchors.rightMargin: -2
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.bluetoothOpenRequested()
                }
            }

            Item {
                visible: root.batteryReveal > 0
                width: root.batteryReveal * (8 + root.indicatorSpacing)
                height: 14
                opacity: root.batteryReveal
                scale: 0.8 + root.batteryReveal * 0.2

                VerticalBatteryIndicator {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }

                    width: implicitWidth
                    height: implicitHeight
                    percentage: root.displayedBatteryPercentage
                    pulseOpacity: root.batteryCritical
                        ? root.criticalPulseOpacity
                        : 1
                    indicatorColor: root.batteryCritical
                        ? "#ff5f57"
                        : "#69db7c"
                    charging: batteryState.powerConnected
                }
            }

            Item {
                visible: root.notificationCount > 0
                width: root.indicatorSpacing
                height: 1
            }

            NotificationDot {
                anchors.verticalCenter: parent.verticalCenter
                width: implicitWidth
                height: implicitHeight
                notificationCount: root.notificationCount

                onClicked: root.notificationToggleRequested()
            }

        }
    }

    Rectangle {
        id: criticalOutline

        anchors.fill: parent
        visible: root.batteryCritical
        radius: root.radius
        color: "transparent"
        border.width: 2
        border.color: "#ff5f57"
        opacity: root.criticalPulseOpacity
        z: 2
    }

    SequentialAnimation {
        running: root.batteryCritical
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "criticalPulseOpacity"
            from: 0.05
            to: 1
            duration: 400
            easing.type: Easing.InOutSine
        }

        NumberAnimation {
            target: root
            property: "criticalPulseOpacity"
            from: 1
            to: 0.05
            duration: 600
            easing.type: Easing.InOutSine
        }
    }
}
