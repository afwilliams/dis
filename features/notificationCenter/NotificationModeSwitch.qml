import QtQuick

Item {
    id: root

    required property bool checked

    signal toggled(bool checked)

    implicitWidth: 30
    implicitHeight: 16

    Rectangle {
        id: track

        anchors.fill: parent
        radius: height / 2
        color: root.checked ? "#4f82c7" : "#303030"
        border.width: 1
        border.color: root.checked ? "#6aa9ff" : "#444444"

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }

        Rectangle {
            width: 12
            height: 12
            x: root.checked ? 16 : 2
            y: 2
            radius: 6
            color: root.checked ? "#f5f5f5" : "#9a9a9a"

            Behavior on x {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }
    }

    MouseArea {
        anchors {
            fill: parent
            margins: -4
        }

        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
