import QtQuick
import QtQuick.Layouts
import qs.ui.island

ColumnLayout {
    id: root

    required property BluetoothConnection connection

    spacing: 8

    onEnabledChanged: {
        if (enabled)
            cancelButton.forceActiveFocus();
    }

    BluetoothDeviceRow {
        Layout.fillWidth: true
        Layout.preferredHeight: 64
        device: root.connection.device
        connected: root.connection.device?.connected ?? false
        showActions: false
        statusText: root.connection.disconnecting ? "Desconectando…"
            : root.connection.forgetting ? "Olvidando dispositivo…"
            : root.connection.device?.connected ? "Conectado"
            : "Emparejado · Desconectado"
    }

    Text {
        Layout.fillWidth: true
        text: root.connection.device?.connected
            ? `¿Desconectar y olvidar «${root.connection.device.name}»?`
            : `¿Olvidar «${root.connection.device?.name ?? "este dispositivo"}»?`
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: "#f5f5f5"
        font.pixelSize: 12
    }

    Text {
        Layout.fillWidth: true
        text: "Se eliminará el emparejamiento guardado. Para usarlo después, tendrás que emparejarlo de nuevo."
        color: "#b8b8b8"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Text {
        Layout.fillWidth: true
        visible: root.connection.message.length > 0
        text: root.connection.message
        color: root.connection.errorMessage ? "#ff9b94" : "#b8b8b8"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: 6

        IslandActionButton {
            id: cancelButton

            text: root.connection.busy ? "En curso…" : "Cancelar"
            enabled: !root.connection.busy
            onClicked: root.connection.cancelForget()
        }

        IslandActionButton {
            text: root.connection.busy
                ? root.connection.disconnecting ? "Desconectando…" : "Olvidando…"
                : root.connection.device?.connected
                    ? "Desconectar y olvidar" : "Olvidar dispositivo"
            enabled: !root.connection.busy && !!root.connection.device
                && (root.connection.device.paired || root.connection.device.bonded)
            highlighted: true
            onClicked: root.connection.confirmForget()
        }
    }
}
