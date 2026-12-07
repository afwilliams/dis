import QtQuick
import QtQuick.Controls
import QtQuick.Shapes
import Quickshell.Networking
import qs.ui.island

Rectangle {
    id: root

    required property var network
    property bool current: false
    property bool selectable: false
    property bool actionsEnabled: false
    property bool disconnecting: false
    readonly property bool saved: network?.known ?? false

    signal selected()
    signal disconnectRequested()
    signal forgetRequested()

    implicitHeight: 30
    radius: 7
    color: current ? "#192330"
        : hover.hovered || activeFocus ? "#252525" : "#171717"
    activeFocusOnTab: selectable

    Keys.onReturnPressed: if (selectable) selected()
    Keys.onEnterPressed: if (selectable) selected()
    Keys.onSpacePressed: if (selectable) selected()

    Item {
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            right: actions.left
        }

        HoverHandler {
            id: hover

            enabled: root.selectable
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            enabled: root.selectable
            onTapped: root.selected()
        }
    }

    WifiIcon {
        id: signalIcon

        anchors {
            left: parent.left
            leftMargin: 8
            verticalCenter: parent.verticalCenter
        }

        width: implicitWidth
        height: implicitHeight
        scale: 1.2
        transformOrigin: Item.Left
        signalOnly: true
        wifiOn: true
        connected: false
        connecting: false
        signalStrength: root.network?.signalStrength ?? 0
        connectedColor: "#b8b8b8"
        disconnectedColor: "#494949"

        Accessible.role: Accessible.Graphic
        Accessible.name: `Intensidad de señal: ${Math.round(signalStrength * 100)} %`
    }

    Column {
        anchors {
            left: signalIcon.right
            leftMargin: 10 + signalIcon.width * (signalIcon.scale - 1)
            right: actions.left
            rightMargin: 8
            verticalCenter: parent.verticalCenter
        }

        Row {
            width: parent.width
            spacing: 5

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, parent.width
                    - (savedIcon.visible ? savedIcon.width + parent.spacing : 0))
                text: root.network?.name || "Red sin nombre"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: "#f5f5f5"
                font.pixelSize: 11
            }

            Shape {
                id: savedIcon

                anchors.verticalCenter: parent.verticalCenter
                visible: !root.current && root.saved
                width: 9
                height: 11

                Accessible.role: Accessible.Graphic
                Accessible.name: "Red guardada"
                ToolTip.visible: savedHover.hovered
                ToolTip.delay: 450
                ToolTip.text: savedIcon.Accessible.name

                HoverHandler {
                    id: savedHover
                }

                ShapePath {
                    strokeColor: "#8fbdff"
                    strokeWidth: 1
                    fillColor: "transparent"
                    joinStyle: ShapePath.RoundJoin

                    PathSvg {
                        path: "M 1.5 1.5 H 7.5 V 9.5 L 4.5 7 L 1.5 9.5 Z"
                    }
                }
            }
        }

        Text {
            width: parent.width
            text: {
                if (root.current)
                    return "Conectada";

                switch (root.network?.security) {
                case WifiSecurityType.Open:
                    return "Abierta";
                case WifiSecurityType.Unknown:
                case undefined:
                    return "Seguridad desconocida";
                default:
                    return "Protegida";
                }
            }
            color: root.current ? "#8fbdff" : "#b8b8b8"
            font.pixelSize: 10
        }
    }

    Row {
        id: actions

        anchors {
            right: parent.right
            rightMargin: root.current || root.saved ? 8 : 0
            verticalCenter: parent.verticalCenter
        }

        spacing: 4

        IslandActionButton {
            visible: root.current
            enabled: root.actionsEnabled
            text: root.disconnecting ? "Desconectando…" : "Desconectar"
            onClicked: root.disconnectRequested()
        }

        IslandActionButton {
            id: menuButton

            visible: root.saved
            enabled: root.actionsEnabled
            width: 28
            text: "⋯"
            Accessible.name: "Opciones de la red"
            onClicked: networkMenu.open()

            Menu {
                id: networkMenu

                popupType: Popup.Item
                x: menuButton.width - width
                y: (menuButton.height - height) / 2
                width: 164
                padding: 4

                background: Rectangle {
                    radius: 8
                    color: "#212121"
                    border.color: "#383838"
                }

                MenuItem {
                    id: forgetItem

                    text: root.current ? "Desconectar y olvidar" : "Olvidar red"
                    onTriggered: root.forgetRequested()

                    contentItem: Text {
                        text: forgetItem.text
                        verticalAlignment: Text.AlignVCenter
                        color: "#ff9b94"
                        font.pixelSize: 11
                    }

                    background: Rectangle {
                        radius: 5
                        color: forgetItem.highlighted ? "#373030" : "transparent"
                    }
                }
            }
        }
    }
}
