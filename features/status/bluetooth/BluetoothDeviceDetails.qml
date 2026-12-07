import QtQuick
import QtQuick.Layouts
import qs.ui.island

ColumnLayout {
    id: root

    required property BluetoothConnection connection

    spacing: 8

    onEnabledChanged: {
        if (enabled)
            backButton.forceActiveFocus();
    }

    BluetoothDeviceRow {
        Layout.fillWidth: true
        Layout.preferredHeight: 64
        device: root.connection.device
        statusText: root.connection.statusText
    }

    Text {
        Layout.fillWidth: true
        visible: !root.connection.pairingActive && text.length > 0
        text: root.connection.message
        color: root.connection.errorMessage ? "#ff9b94" : "#b8b8b8"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    BluetoothPairingPrompt {
        Layout.fillWidth: true
        visible: root.connection.pairingActive
        connection: root.connection
    }

    RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: 6
        visible: !root.connection.pairingActive

        IslandActionButton {
            id: backButton

            text: "Volver"
            onClicked: root.connection.back()
        }

        IslandActionButton {
            visible: root.connection.canPair
            text: "Emparejar"
            enabled: root.connection.canPair
            highlighted: true
            onClicked: root.connection.pairSelected()
        }

        IslandActionButton {
            visible: !!(root.connection.device?.paired || root.connection.device?.bonded)
            text: "Olvidar"
            enabled: !root.connection.busy
            onClicked: root.connection.requestForget(root.connection.device, true)
        }

        IslandActionButton {
            text: root.connection.connecting ? "Conectando…" : "Conectar"
            enabled: root.connection.canConnect
            highlighted: true
            onClicked: root.connection.connectSelected()
        }
    }
}
