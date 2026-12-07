import QtQuick
import QtQuick.Controls
import Quickshell.Bluetooth
import qs.ui.island

Rectangle {
    id: root

    required property var device
    property bool connected: false
    property bool selectable: false
    property bool showActions: true
    property bool actionsEnabled: true
    property string statusText: connected ? "Conectado" : ""
    property BluetoothConnection connection: null

    signal selected()
    signal forgetRequested()

    radius: 7
    color: connected ? "#192330" : hover.hovered || activeFocus ? "#252525" : "#171717"
    activeFocusOnTab: selectable

    Keys.onReturnPressed: if (selectable) selected()
    Keys.onEnterPressed: if (selectable) selected()
    Keys.onSpacePressed: if (selectable) selected()

    HoverHandler {
        id: hover

        enabled: root.selectable
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        enabled: root.selectable
        onTapped: root.selected()
    }

    Row {
        id: actions

        anchors {
            right: parent.right
            rightMargin: root.connected ? 8 : 10
            verticalCenter: parent.verticalCenter
        }

        spacing: 4
        visible: root.connected && root.showActions

        IslandActionButton {
            text: root.connection?.disconnecting
                ? "Desconectando…" : "Desconectar"
            enabled: root.actionsEnabled && !!root.device?.connected
                && root.device.state !== BluetoothDeviceState.Disconnecting
                && !(root.connection?.busy ?? false)
            onClicked: root.connection?.disconnectFrom(root.device)
        }

        IslandActionButton {
            id: optionsButton

            visible: !!(root.device?.paired || root.device?.bonded)
            enabled: root.actionsEnabled
            width: 28
            text: "⋯"
            Accessible.name: "Opciones del dispositivo"
            onClicked: optionsMenu.open()

            Menu {
                id: optionsMenu

                popupType: Popup.Item
                x: optionsButton.width - width
                y: (optionsButton.height - height) / 2
                width: 180
                padding: 4

                background: Rectangle {
                    radius: 8
                    color: "#212121"
                    border.color: "#383838"
                }

                MenuItem {
                    id: forgetItem

                    text: "Desconectar y olvidar"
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

    BluetoothDeviceIcon {
        id: iconSlot

        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }

        iconName: root.device?.icon ?? ""
        deviceName: root.device?.name ?? root.device?.deviceName ?? ""
    }

    Column {
        anchors {
            left: iconSlot.right
            leftMargin: 10
            right: root.connected ? actions.left : parent.right
            rightMargin: root.connected ? 6 : 10
            verticalCenter: parent.verticalCenter
        }

        Text {
            width: parent.width
            text: root.device?.name || root.device?.address || "Dispositivo sin nombre"
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: "#f5f5f5"
            font.pixelSize: 11
        }

        Text {
            visible: text.length > 0
            text: root.statusText && iconSlot.typeLabel
                ? `${iconSlot.typeLabel} · ${root.statusText}`
                : root.statusText || iconSlot.typeLabel
            color: root.connected ? "#8fbdff" : "#b8b8b8"
            font.pixelSize: 10
        }
    }
}
