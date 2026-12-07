import QtQuick
import QtQuick.Layouts
import qs.ui.island

ColumnLayout {
    id: root

    required property string networkName
    required property bool connected
    required property bool busy
    required property string message

    signal confirmed()
    signal cancelled()

    spacing: 8

    onEnabledChanged: {
        if (enabled)
            cancelButton.forceActiveFocus();
    }

    Text {
        Layout.fillWidth: true
        text: `¿Olvidar «${root.networkName}»?`
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: "#f5f5f5"
        font.pixelSize: 12
    }

    Text {
        Layout.fillWidth: true
        text: "Se eliminará el perfil guardado. Si la red pide contraseña, tendrás que escribirla de nuevo."
        color: "#b8b8b8"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Text {
        Layout.fillWidth: true
        visible: root.message.length > 0
        text: root.message
        color: root.busy ? "#b8b8b8" : "#ff9b94"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: 6

        IslandActionButton {
            id: cancelButton

            text: root.busy ? "Volver" : "Cancelar"
            onClicked: root.cancelled()
        }

        IslandActionButton {
            text: root.connected ? "Desconectar y olvidar" : "Olvidar red"
            enabled: !root.busy
            highlighted: true
            onClicked: root.confirmed()
        }
    }
}
