import QtQuick
import QtQuick.Shapes

Item {
    id: root

    required property MediaPlaybackController controller

    property int barCount: 4
    readonly property int barWidth: 3
    readonly property bool visualizing: controller.visualizerActive

    implicitWidth: barCount * barWidth + (barCount - 1) * bars.spacing
    implicitHeight: 14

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
            model: root.barCount

            delegate: Item {
                id: bar

                required property int index
                readonly property real level: {
                    const levels = root.controller.visualizerLevels;
                    const position = index * (levels.length - 1) / Math.max(1, root.barCount - 1);
                    const start = Math.floor(position);
                    const end = Math.ceil(position);
                    return levels[start] + (levels[end] - levels[start]) * (position - start);
                }

                width: root.barWidth
                height: bars.height

                Rectangle {
                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        bottom: parent.bottom
                    }

                    width: parent.width
                    height: root.visualizing
                        ? Math.max(1, bars.height * bar.level)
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
}
