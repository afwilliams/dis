import QtQuick
import qs.features.status.battery
import qs.features.status.clock
import qs.features.status.wifi
import qs.features.workspaceContext
import qs.ui.island

IslandSurface {
    id: root

    required property var screen

    property int openAppCount: 0

    implicitWidth: openAppCount === 0
        ? 232
        : 242 + Math.max(0, openAppCount - 4) * 22

    contentComponent: Item {
        Binding {
            target: root
            property: "openAppCount"
            value: workspaceContext.appCount
        }

        WorkspaceContextDisplay {
            id: workspaceContext

            anchors {
                left: parent.left
                leftMargin: -5
                verticalCenter: parent.verticalCenter
            }

            width: implicitWidth
            height: implicitHeight
            screen: root.screen
            showApps: false
        }

        ClockDisplay {
            anchors.centerIn: parent
        }

        Row {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            spacing: 7

            BatteryIndicator {
                anchors.verticalCenter: parent.verticalCenter
                width: implicitWidth
                height: implicitHeight
            }

            WifiIndicator {
                anchors.verticalCenter: parent.verticalCenter
                width: implicitWidth
                height: implicitHeight
            }
        }
    }
}
