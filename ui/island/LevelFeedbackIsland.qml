import QtQuick
import QtQuick.Shapes

IslandSurface {
    id: root

    required property string iconPath
    required property int fillPercent
    required property string label
    property bool dimmed: false

    implicitWidth: 260
    implicitHeight: 46
    contentPadding: 10
    contentHorizontalPadding: 14

    contentComponent: Item {
        Shape {
            id: icon

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24

            ShapePath {
                strokeColor: root.dimmed ? "#a8a8a8" : "#f5f5f5"
                strokeWidth: 1.5
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg { path: root.iconPath }
            }
        }

        Rectangle {
            anchors {
                left: icon.right
                right: level.left
                leftMargin: 9
                rightMargin: 9
                verticalCenter: parent.verticalCenter
            }

            height: 4
            radius: height / 2
            color: "#303030"

            Rectangle {
                width: parent.width * Math.max(0, Math.min(root.fillPercent, 100)) / 100
                height: parent.height
                radius: height / 2
                color: "#8fbdff"

                Behavior on width {
                    NumberAnimation {
                        duration: 110
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        Text {
            id: level

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 62
            text: root.label
            horizontalAlignment: Text.AlignRight
            color: root.dimmed ? "#a8a8a8" : "#f5f5f5"
            font.pixelSize: 12
        }
    }
}
