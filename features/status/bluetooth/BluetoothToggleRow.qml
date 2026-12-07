import QtQuick
import QtQuick.Controls

Item {
    id: root

    required property string label
    required property bool checked
    required property bool switchEnabled
    required property string description

    signal requestedEnabled(bool enabled)

    implicitHeight: 22

    Text {
        anchors {
            left: parent.left
            right: toggle.left
            rightMargin: 8
            verticalCenter: parent.verticalCenter
        }

        text: root.label
        color: toggle.enabled ? "#b8b8b8" : "#777777"
        font.pixelSize: 11
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    Switch {
        id: toggle

        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }

        width: 34
        height: 20
        padding: 0
        checkable: false
        checked: root.checked
        enabled: root.switchEnabled
        Accessible.name: `${root.label}, ${checked ? "activado" : "desactivado"}`
        Accessible.description: root.description
        onClicked: root.requestedEnabled(!root.checked)

        indicator: Rectangle {
            x: toggle.leftPadding
            y: (toggle.height - height) / 2
            implicitWidth: 34
            implicitHeight: 18
            radius: height / 2
            color: toggle.checked ? "#294363" : "#303030"
            border.color: toggle.visualFocus
                ? "#7194c7" : toggle.checked ? "#4979b8" : "#505050"

            Rectangle {
                width: 12
                height: 12
                radius: width / 2
                x: toggle.checked ? parent.width - width - 3 : 3
                anchors.verticalCenter: parent.verticalCenter
                color: toggle.enabled ? "#f5f5f5" : "#888888"

                Behavior on x {
                    NumberAnimation {
                        duration: 130
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        contentItem: Item {}

        ToolTip.visible: hovered
        ToolTip.delay: 500
        ToolTip.text: root.description

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
    }
}
