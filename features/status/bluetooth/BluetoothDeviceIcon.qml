import QtQuick
import QtQuick.Shapes
import Quickshell
import "BluetoothDeviceType.js" as BluetoothDeviceType

Item {
    id: root

    required property string iconName
    property string deviceName: ""

    readonly property string typeLabel: BluetoothDeviceType.labelForDevice({
        icon: iconName,
        name: deviceName
    })
    readonly property var metadata: {
        if (BluetoothDeviceType.labelForDevice({
                icon: iconName,
                name: deviceName
            }) === "Televisor") {
            return {
                path: "M3 4 H21 V17 H3 Z M9 21 H15 M12 17 V21"
            };
        }

        switch (iconName) {
        case "input-keyboard":
            return {
                path: "M4 6 H20 Q22 6 22 8 V16 Q22 18 20 18 H4 Q2 18 2 16 V8 Q2 6 4 6 Z"
                    + " M6 10 H7 M11 10 H13 M17 10 H18 M6 14 H7 M10 14 H14 M17 14 H18"
            };
        case "input-mouse":
            return {
                path: "M12 2 C8.7 2 6 4.7 6 8 V16 A6 6 0 0 0 18 16 V8 C18 4.7 15.3 2 12 2 Z"
                    + " M12 2 V9 M6 9 H18"
            };
        case "audio-headset":
        case "audio-headphones":
            return {
                path: "M3 15 V12 A9 9 0 0 1 21 12 V15"
                    + " M3 14 H6 Q8 14 8 16 V19 Q8 21 6 21 H5 Q3 21 3 19 Z"
                    + " M21 14 H18 Q16 14 16 16 V19 Q16 21 18 21 H19 Q21 21 21 19 Z"
            };
        case "audio-speakers":
            return {
                path: "M3 9 H7 L12 5 V19 L7 15 H3 Z M16 9 A4 4 0 0 1 16 15"
                    + " M19 6 A8 8 0 0 1 19 18"
            };
        case "input-gaming":
            return {
                path: "M8 7 H16 C19 7 21 10 22 15 Q23 19 20 19 Q18 19 16 16"
                    + " H8 Q6 19 4 19 Q1 19 2 15 C3 10 5 7 8 7 Z"
                    + " M6 12 H10 M8 10 V14 M16 11 H16.1 M18 13 H18.1"
            };
        case "phone":
        case "phone-smartphone":
        case "smartphone":
        case "cellphone":
            return {
                path: "M7 2 H17 Q19 2 19 4 V20 Q19 22 17 22 H7 Q5 22 5 20 V4 Q5 2 7 2 Z"
                    + " M10 19 H14"
            };
        default:
            return null;
        }
    }

    implicitWidth: 24
    implicitHeight: 24

    Shape {
        anchors.fill: parent
        visible: root.metadata !== null

        ShapePath {
            fillColor: "transparent"
            strokeColor: "#b8b8b8"
            strokeWidth: 1.5
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg { path: root.metadata?.path ?? "" }
        }
    }

    Image {
        id: themeIcon

        anchors.fill: parent
        visible: status === Image.Ready
        source: root.metadata === null && root.iconName.length
            ? Quickshell.iconPath(root.iconName, true) : ""
        sourceSize.width: width
        sourceSize.height: height
        fillMode: Image.PreserveAspectFit
    }

    BluetoothIcon {
        anchors.centerIn: parent
        visible: root.metadata === null && !themeIcon.visible
        width: implicitWidth
        height: implicitHeight
        scale: 1.4
    }
}
