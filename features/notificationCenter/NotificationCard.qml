import QtQuick
import QtQuick.Controls
import QtQml.Models
import qs.ui.island

Rectangle {
    id: root

    required property int notificationId
    required property string appName
    required property string desktopEntry
    required property string bluetoothIconName
    required property string bluetoothDeviceName
    required property string summary
    required property string body
    required property real timestamp
    required property string actionLabels

    signal dismissRequested(int notificationId)
    signal actionRequested(int notificationId, int actionIndex)

    readonly property string timeLabel: {
        const date = new Date(timestamp);
        return Qt.formatTime(date, "HH:mm");
    }

    implicitHeight: 64
    radius: 10
    color: "#151515"

    NotificationAppIcon {
        id: appIcon

        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }

        appName: root.appName
        desktopEntry: root.desktopEntry
        bluetoothIconName: root.bluetoothIconName
        bluetoothDeviceName: root.bluetoothDeviceName
    }

    Item {
        anchors {
            left: appIcon.right
            right: actionButton.visible ? actionButton.left : closeButton.left
            top: parent.top
            bottom: parent.bottom
            leftMargin: 9
            rightMargin: 8
        }

        Text {
            id: appLabel

            anchors {
                left: parent.left
                right: timeLabel.left
                top: parent.top
                topMargin: 7
                rightMargin: 6
            }

            text: root.appName
            color: "#8fbdff"
            font.pixelSize: 10
            font.weight: Font.Medium
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }

        Text {
            id: timeLabel

            anchors {
                right: parent.right
                baseline: appLabel.baseline
            }

            text: root.timeLabel
            color: "#777777"
            font.pixelSize: 9
        }

        Text {
            id: summaryLabel

            anchors {
                left: parent.left
                right: parent.right
                top: appLabel.bottom
                topMargin: 2
            }

            text: root.summary
            color: "#f5f5f5"
            font.pixelSize: 11
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }

        Text {
            anchors {
                left: parent.left
                right: parent.right
                top: summaryLabel.bottom
                topMargin: 1
            }

            text: root.body
            visible: root.body.length > 0
            color: "#a8a8a8"
            font.pixelSize: 10
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }
    }

    IslandActionButton {
        id: actionButton

        anchors.right: closeButton.left
        anchors.verticalCenter: parent.verticalCenter
        width: 26
        text: "⋯"
        visible: actionModel.count > 0
        Accessible.name: "Acciones de la notificación"
        onClicked: actionMenu.open()

        Menu {
            id: actionMenu

            popupType: Popup.Item
            x: actionButton.width - width

            Instantiator {
                id: actionModel
                model: JSON.parse(root.actionLabels)

                delegate: MenuItem {
                    required property string modelData
                    required property int index

                    text: modelData
                    onTriggered: root.actionRequested(root.notificationId, index)
                }

                onObjectAdded: (index, object) => actionMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => actionMenu.removeItem(object)
            }
        }
    }

    Item {
        id: closeButton

        anchors {
            right: parent.right
            rightMargin: 7
            verticalCenter: parent.verticalCenter
        }

        width: 20
        height: 28

        Text {
            anchors.centerIn: parent
            text: "×"
            color: closeArea.containsMouse ? "#f5f5f5" : "#777777"
            font.pixelSize: 15
        }

        MouseArea {
            id: closeArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismissRequested(root.notificationId)
        }
    }
}
