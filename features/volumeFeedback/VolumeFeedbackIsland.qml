import QtQuick
import QtQuick.Shapes
import qs.ui.island

IslandSurface {
    id: root

    required property int volumePercent
    required property bool muted

    implicitWidth: 260
    implicitHeight: 46
    contentPadding: 10
    contentHorizontalPadding: 14

    contentComponent: Item {
        Shape {
            id: speaker

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24

            ShapePath {
                strokeColor: root.muted ? "#a8a8a8" : "#f5f5f5"
                strokeWidth: 1.5
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg {
                    path: "M3 9 H6 L11 5 V19 L6 15 H3 Z"
                        + (root.muted ? " M15 9 L21 15 M21 9 L15 15"
                            : root.volumePercent > 0
                                ? " M15 9 A4 4 0 0 1 15 15 M18 6 A8 8 0 0 1 18 18" : "")
                }
            }
        }

        Rectangle {
            anchors {
                left: speaker.right
                right: level.left
                leftMargin: 9
                rightMargin: 9
                verticalCenter: parent.verticalCenter
            }

            height: 4
            radius: height / 2
            color: "#303030"

            Rectangle {
                width: root.muted ? 0 : parent.width * Math.min(root.volumePercent, 100) / 100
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
            text: root.muted ? "Silenciado" : `${root.volumePercent} %`
            horizontalAlignment: Text.AlignRight
            color: root.muted ? "#a8a8a8" : "#f5f5f5"
            font.pixelSize: 12
        }
    }
}
