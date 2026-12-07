import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    property color bluetoothColor: "#9a9a9a"
    property bool poweredOff: false

    implicitWidth: 8
    implicitHeight: 13

    ShapePath {
        strokeColor: root.bluetoothColor
        strokeWidth: 1.4
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin

        PathSvg {
            path: root.poweredOff
                ? "M4 4 V1 L7 3.5 L5.7 4.8 M1 9.5 L2.3 8.2 M4 9 V12 L5.4 10.8 M0.8 2 L7.2 11"
                : "M1 3.5 L7 9.5 L4 12 V1 L7 3.5 L1 9.5"
        }
    }
}
