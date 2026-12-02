import QtQuick
import qs.features.notificationFeedback
import qs.features.status.battery
import qs.features.workspaceContext
import qs.ui.island

IslandSurface {
    id: root

    required property var screen
    required property int notificationCount
    required property int notificationFeedbackRevision

    signal notificationToggleRequested()

    property bool previewCriticalBattery: false
    property real criticalPulseOpacity: 0.05
    property real batteryReveal: 0
    property bool batteryRevealInitialized: false

    readonly property bool batteryCritical: previewCriticalBattery
        || (batteryState.available
            && !batteryState.powerConnected
            && batteryState.percentage <= 20)
    readonly property bool batteryVisible: batteryCritical
        || batteryState.powerConnected
    readonly property real displayedBatteryPercentage: previewCriticalBattery
        ? 15
        : batteryState.percentage

    implicitWidth: batteryVisible ? 170 : 156
    implicitHeight: 30
    contentPadding: 9
    cornerRadius: 12
    transform: Translate {
        x: notificationShake.offset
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

    contentComponent: Item {
        WorkspaceContextState {
            id: workspaceState

            screen: root.screen
        }

        AnimatedWorkspaceLabel {
            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
            }

            width: implicitWidth
            height: implicitHeight
            label: workspaceState.label
        }

        MinimalClockDisplay {
            anchors.centerIn: parent
        }

        Row {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            spacing: 0

            MinimalWifiIndicator {
                anchors.verticalCenter: parent.verticalCenter
                width: implicitWidth
                height: implicitHeight
            }

            Item {
                visible: root.notificationCount > 0
                width: 4
                height: 1
            }

            NotificationDot {
                anchors.verticalCenter: parent.verticalCenter
                width: implicitWidth
                height: implicitHeight
                notificationCount: root.notificationCount

                onClicked: root.notificationToggleRequested()
            }

            Item {
                visible: root.batteryReveal > 0
                width: root.batteryReveal * (
                    8 + (root.notificationCount > 0 ? 6 : 4)
                )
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
