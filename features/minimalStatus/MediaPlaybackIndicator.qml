import QtQuick
import QtQuick.Shapes
import qs.features.mediaPlayback

Item {
    id: root

    required property MediaPlaybackController controller

    signal clicked()

    readonly property bool visualizing: controller.visualizerActive

    implicitWidth: 18
    implicitHeight: 14
    visible: controller.isPlaying

    Shape {
        anchors.centerIn: parent
        width: 14
        height: 14
        visible: root.controller.outputSilent

        ShapePath {
            strokeColor: "#8fbdff"
            strokeWidth: 1.2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: "M1.5 5 H3.5 L6.5 2.5 V11.5 L3.5 9 H1.5 Z M9 5 L12.5 9 M12.5 5 L9 9"
            }
        }
    }

    Row {
        id: bars

        anchors.centerIn: parent
        height: 10
        spacing: 2
        visible: !root.controller.outputSilent
        opacity: root.visualizing ? 1 : 0.45

        Repeater {
            model: 4

            delegate: Item {
                id: bar

                required property int index

                width: 3
                height: bars.height

                Rectangle {
                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        bottom: parent.bottom
                    }

                    width: parent.width
                    height: root.visualizing
                        ? Math.max(1, bars.height * root.controller.visualizerLevels[bar.index])
                        : 2
                    radius: 1.5
                    color: "#8fbdff"

                    Behavior on height {
                        NumberAnimation {
                            duration: 75
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
