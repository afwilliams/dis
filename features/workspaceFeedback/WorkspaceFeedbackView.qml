import QtQuick
import qs.features.workspaceContext

Item {
    id: root

    required property string label
    required property var appIds

    readonly property int appCount: appIds.length

    implicitWidth: contentRow.implicitWidth
    implicitHeight: 34

    Row {
        id: contentRow

        anchors.centerIn: parent
        spacing: 10

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34
            radius: width / 2
            color: "#f5f5f5"

            Text {
                anchors.centerIn: parent
                text: root.label
                color: "#0a0a0a"
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.appCount > 0
            width: 1
            height: 24
            radius: width / 2
            color: "#787878"
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.appCount > 0
            spacing: 6

            Repeater {
                model: root.appIds

                WorkspaceAppIcon {
                    required property string modelData

                    appId: modelData
                    iconSize: 26
                }
            }
        }
    }
}
