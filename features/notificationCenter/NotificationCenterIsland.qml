import QtQuick
import qs.ui.island

IslandSurface {
    id: root

    required property var notificationModel
    required property int pendingCount
    required property bool doNotDisturb

    signal closeRequested()
    signal dismissRequested(int notificationId)
    signal actionRequested(int notificationId, int actionIndex)
    signal clearRequested()
    signal doNotDisturbToggled(bool checked)

    readonly property int visibleNotificationCount: Math.min(
        3,
        notificationModel.count
    )
    readonly property bool scrollable: notificationModel.count > 3

    implicitWidth: 360
    implicitHeight: visibleNotificationCount > 0
        ? 76 + visibleNotificationCount * 68
        : 136
    contentPadding: 12
    cornerRadius: 14
    requestsKeyboardFocus: true

    contentComponent: Column {
        spacing: 4

        Item {
            width: parent.width
            height: 20

            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }

                text: `Notificaciones · ${root.pendingCount}`
                color: "#f5f5f5"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                id: clearLabel

                anchors {
                    right: closeLabel.left
                    rightMargin: 12
                    verticalCenter: parent.verticalCenter
                }

                visible: root.pendingCount > 0
                text: "Limpiar"
                color: clearArea.containsMouse ? "#8fbdff" : "#7194c7"
                font.pixelSize: 10

                MouseArea {
                    id: clearArea

                    anchors {
                        fill: parent
                        margins: -6
                    }

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.clearRequested()
                }
            }

            Text {
                id: closeLabel

                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                text: "×"
                color: closeArea.containsMouse ? "#f5f5f5" : "#777777"
                font.pixelSize: 16

                MouseArea {
                    id: closeArea

                    anchors {
                        fill: parent
                        margins: -6
                    }

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        Item {
            width: parent.width
            height: 24

            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }

                text: "No molestar"
                color: "#b8b8b8"
                font.pixelSize: 11
            }

            NotificationModeSwitch {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                checked: root.doNotDisturb
                onToggled: checked => root.doNotDisturbToggled(checked)
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }

                height: 1
                color: "#202020"
            }
        }

        Item {
            width: parent.width
            height: root.visibleNotificationCount * 68
            visible: root.visibleNotificationCount > 0

            ListView {
                id: notificationList

                property int previousCount: 0

                anchors.fill: parent
                clip: true
                model: root.notificationModel
                spacing: 4
                interactive: root.scrollable
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.VerticalFlick

                Component.onCompleted: {
                    previousCount = count;
                    positionViewAtBeginning();
                }

                onCountChanged: {
                    if (count > previousCount)
                        Qt.callLater(positionViewAtBeginning);

                    previousCount = count;
                }

                delegate: NotificationCard {
                    required property int index

                    width: ListView.view.width - (root.scrollable ? 8 : 0)
                    height: 64

                    onDismissRequested: notificationId => {
                        root.dismissRequested(notificationId);
                    }
                    onActionRequested: (notificationId, actionIndex) => {
                        root.actionRequested(notificationId, actionIndex);
                    }
                }
            }

            Rectangle {
                id: scrollTrack

                anchors {
                    top: parent.top
                    right: parent.right
                    bottom: parent.bottom
                }

                visible: root.scrollable
                width: 3
                radius: 2
                color: "#242424"

                Rectangle {
                    width: parent.width
                    height: Math.max(
                        18,
                        parent.height
                            * notificationList.visibleArea.heightRatio
                    )
                    y: Math.min(
                        parent.height - height,
                        parent.height
                            * notificationList.visibleArea.yPosition
                    )
                    radius: 2
                    color: "#6aa9ff"
                    opacity: notificationList.moving ? 0.9 : 0.55

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 140
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: 48
            visible: root.visibleNotificationCount === 0

            Text {
                anchors.centerIn: parent
                width: parent.width
                text: "No hay notificaciones"
                color: "#777777"
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }
    }
}
