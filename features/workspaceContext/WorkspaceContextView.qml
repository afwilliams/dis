import QtQuick

Rectangle {
    id: root

    required property string label
    required property var appIds

    property bool showApps: true
    property int capsuleHeight: 20
    property int horizontalPadding: 10
    property int labelFontSize: 12
    property int dividerHeight: 12
    property real iconSize: 16
    property real iconSpacing: -5

    readonly property int appCount: showApps ? appIds.length : 0

    implicitWidth: Math.max(22, contentRow.implicitWidth + horizontalPadding)
    implicitHeight: capsuleHeight
    radius: height / 2
    color: "#f5f5f5"

    Row {
        id: contentRow

        anchors.centerIn: parent
        spacing: 3

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: "#0a0a0a"
            font.pixelSize: root.labelFontSize
            font.weight: Font.Medium
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.appCount > 0
            width: 1
            height: root.dividerHeight
            radius: width / 2
            color: "#b8b8b8"
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.appCount > 0
            spacing: root.iconSpacing

            Repeater {
                model: root.appIds

                WorkspaceAppIcon {
                    required property int index
                    required property string modelData

                    appId: modelData
                    iconSize: root.iconSize
                    z: index
                }
            }
        }
    }
}
