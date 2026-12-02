import QtQuick

Item {
    id: root

    required property int notificationCount

    signal clicked()

    implicitWidth: 4
    implicitHeight: 14
    visible: notificationCount > 0

    Rectangle {
        anchors.centerIn: parent
        width: 4
        height: 4
        radius: 2
        color: "#6aa9ff"
        opacity: 0.72
    }

    MouseArea {
        anchors.centerIn: parent
        width: 16
        height: 20
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
