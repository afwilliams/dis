import QtQuick
import qs.features.notificationCenter
import qs.ui.island

IslandSurface {
    id: root

    required property var notification

    signal closeRequested()
    signal listRequested()
    signal replacementRequested()

    property bool initialized: false
    property var displayedNotification: ({})
    property var pendingNotification: ({})
    readonly property string timeLabel: {
        const date = new Date(
            displayedNotification.timestamp ?? Date.now()
        );
        return Qt.formatTime(date, "HH:mm");
    }
    readonly property bool hasBody: (
        displayedNotification.body ?? ""
    ).trim().length > 0

    implicitWidth: 360
    implicitHeight: hasBody ? 84 : 68
    contentPadding: 12
    cornerRadius: 14

    onNotificationChanged: {
        pendingNotification = notification;

        if (initialized)
            replacementRequested();
    }

    Component.onCompleted: {
        displayedNotification = notification;
        pendingNotification = notification;
        initialized = true;
    }

    contentComponent: Item {
        id: previewContent

        transform: Translate {
            id: contentTranslate
        }

        Connections {
            target: root

            function onReplacementRequested(): void {
                replacementTransition.restart();
            }
        }

        NotificationAppIcon {
            id: appIcon

            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
            }

            appName: root.displayedNotification.appName ?? "Aplicación"
            desktopEntry: root.displayedNotification.desktopEntry ?? ""
            bluetoothIconName: root.displayedNotification.bluetoothIconName ?? ""
            bluetoothDeviceName: root.displayedNotification.bluetoothDeviceName ?? ""
        }

        Item {
            id: textContent

            anchors {
                left: appIcon.right
                right: parent.right
                top: parent.top
                bottom: parent.bottom
                leftMargin: 10
            }

            Item {
                id: header

                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    rightMargin: closeLabel.implicitWidth + 10
                }

                height: 13

                Text {
                    id: appLabel

                    anchors {
                        left: parent.left
                        top: parent.top
                    }

                    width: Math.min(
                        implicitWidth,
                        parent.width
                            - separatorLabel.implicitWidth
                            - timeLabel.implicitWidth
                            - 10
                    )
                    text: root.displayedNotification.appName
                        ?? "Aplicación"
                    color: "#8fbdff"
                    font.pixelSize: 10
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }

                Text {
                    id: separatorLabel

                    anchors {
                        left: appLabel.right
                        leftMargin: 4
                        baseline: appLabel.baseline
                    }

                    text: "·"
                    color: "#555555"
                    font.pixelSize: 9
                }

                Text {
                    id: timeLabel

                    anchors {
                        left: separatorLabel.right
                        leftMargin: 4
                        baseline: appLabel.baseline
                    }

                    text: root.timeLabel
                    color: "#777777"
                    font.pixelSize: 9
                }
            }

            Text {
                id: summaryLabel

                anchors {
                    left: parent.left
                    right: parent.right
                    top: header.bottom
                    topMargin: 1
                }

                text: root.displayedNotification.summary
                    ?? "Notificación"
                color: "#f5f5f5"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }

            Text {
                anchors {
                    left: parent.left
                    right: parent.right
                    top: summaryLabel.bottom
                    topMargin: 2
                }

                visible: text.length > 0
                text: root.displayedNotification.body ?? ""
                color: "#a8a8a8"
                font.pixelSize: 10
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
        }

        Text {
            id: closeLabel

            anchors {
                right: parent.right
                top: parent.top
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

        Text {
            id: listLabel

            anchors {
                right: parent.right
                bottom: parent.bottom
            }

            text: "Ver todas"
            color: listArea.containsMouse ? "#8fbdff" : "#7194c7"
            font.pixelSize: 9

            MouseArea {
                id: listArea

                anchors {
                    fill: parent
                    margins: -6
                }

                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.listRequested()
            }
        }

        SequentialAnimation {
            id: replacementTransition

            ParallelAnimation {
                NumberAnimation {
                    target: previewContent
                    property: "opacity"
                    to: 0
                    duration: 100
                    easing.type: Easing.InCubic
                }

                NumberAnimation {
                    target: contentTranslate
                    property: "y"
                    to: -3
                    duration: 100
                    easing.type: Easing.InCubic
                }
            }

            ScriptAction {
                script: {
                    root.displayedNotification = root.pendingNotification;
                    contentTranslate.y = 3;
                }
            }

            ParallelAnimation {
                NumberAnimation {
                    target: previewContent
                    property: "opacity"
                    to: 1
                    duration: 180
                    easing.type: Easing.OutCubic
                }

                NumberAnimation {
                    target: contentTranslate
                    property: "y"
                    to: 0
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
