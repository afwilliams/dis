import QtQuick
import QtQuick.Shapes
import qs.ui.island

IslandActionButton {
    id: root

    required property string iconPath

    implicitWidth: 82
    implicitHeight: 64

    contentItem: Item {
        Column {
            anchors.centerIn: parent
            spacing: 4

            Shape {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 24
                height: 24

                ShapePath {
                    strokeColor: "#f5f5f5"
                    strokeWidth: 1.5
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin

                    PathSvg { path: root.iconPath }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.text
                color: "#f5f5f5"
                font.pixelSize: 11
            }
        }
    }
}
