import QtQuick
import QtQuick.Shapes
import qs.ui.island

IslandSurface {
    id: root

    required property bool muted

    implicitWidth: 260
    implicitHeight: 46
    contentPadding: 10
    contentHorizontalPadding: 14

    contentComponent: Item {
        Shape {
            id: microphone

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24

            ShapePath {
                strokeColor: root.muted ? "#ff8a80" : "#f5f5f5"
                strokeWidth: 1.5
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg {
                    path: "M12 3 A3 3 0 0 0 9 6 V13 A3 3 0 0 0 15 13 V6 A3 3 0 0 0 12 3 Z"
                        + " M6 11 V13 A6 6 0 0 0 18 13 V11 M12 19 V22 M9 22 H15"
                        + (root.muted ? " M4 4 L20 20" : "")
                }
            }
        }

        Text {
            anchors {
                left: microphone.right
                leftMargin: 10
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            text: root.muted ? "Micrófono silenciado" : "Micrófono activado"
            color: root.muted ? "#ff9b94" : "#f5f5f5"
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }
}
