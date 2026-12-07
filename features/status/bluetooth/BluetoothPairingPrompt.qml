import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.ui.island

ColumnLayout {
    id: root

    required property BluetoothConnection connection

    property string enteredCode: ""

    spacing: 8
    enabled: visible

    onEnabledChanged: {
        if (enabled && (connection.pairingPrompt === "pin"
                || connection.pairingPrompt === "passkey"))
            codeField.forceActiveFocus();
    }

    Text {
        Layout.fillWidth: true
        text: root.connection.pairingPrompt === "pin"
            ? "Introduce el PIN solicitado por el dispositivo."
            : root.connection.pairingPrompt === "passkey"
                ? "Introduce aquí el código que aparece en el otro dispositivo."
                : root.connection.pairingPrompt === "confirm"
                    ? "Comprueba que el código coincide en ambos dispositivos."
                    : root.connection.pairingPrompt === "authorize"
                        ? "El dispositivo solicita permiso para emparejarse."
                        : root.connection.pairingPrompt === "display_pin"
                            ? root.connection.device?.icon === "input-keyboard"
                                ? "Teclea este PIN en el teclado y pulsa Enter."
                                : "Introduce este PIN en el otro dispositivo."
                        : root.connection.pairingPrompt === "display_passkey"
                                ? root.connection.device?.icon === "input-keyboard"
                                    ? "Escribe este código en el teclado y pulsa Enter."
                                    : "Escribe este código en el otro dispositivo."
                                : root.connection.pairingPrompt === "canceling"
                                    ? "Cancelando el emparejamiento…"
                                    : "Esperando la respuesta del dispositivo…"
        color: "#b8b8b8"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        visible: root.connection.pairingCode.length > 0
        text: root.connection.pairingCode
        color: "#f5f5f5"
        font.pixelSize: 24
        font.weight: Font.DemiBold
    }

    Text {
        Layout.fillWidth: true
        visible: root.connection.pairingPrompt === "display_passkey"
            && root.connection.pairingEntered > 0
        text: `Teclas introducidas: ${root.connection.pairingEntered} de 6`
        color: "#b8b8b8"
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
    }

    TextField {
        id: codeField

        Layout.fillWidth: true
        visible: root.connection.pairingPrompt === "pin"
            || root.connection.pairingPrompt === "passkey"
        placeholderText: root.connection.pairingPrompt === "pin" ? "PIN" : "Código"
        text: root.enteredCode
        echoMode: root.connection.pairingPrompt === "pin"
            ? TextInput.Password : TextInput.Normal
        inputMethodHints: root.connection.pairingPrompt === "passkey"
            ? Qt.ImhDigitsOnly : Qt.ImhNone
        maximumLength: root.connection.pairingPrompt === "pin" ? 16 : 6
        onTextChanged: root.enteredCode = text
        onVisibleChanged: if (visible) forceActiveFocus()
        onAccepted: submitButton.clicked()
    }

    Text {
        Layout.fillWidth: true
        visible: root.connection.errorMessage.length > 0
        text: root.connection.errorMessage
        color: "#ff9b94"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: 6

        IslandActionButton {
            text: root.connection.pairingCancelRequested
                ? "Cancelando…" : "Cancelar"
            enabled: !root.connection.pairingCancelRequested
            onClicked: root.connection.cancelPairing()
        }

        IslandActionButton {
            id: submitButton

            visible: root.connection.pairingPrompt === "pin"
                || root.connection.pairingPrompt === "passkey"
            text: "Enviar"
            enabled: root.connection.pairingPrompt === "pin"
                ? root.enteredCode.length > 0
                : /^[0-9]{1,6}$/.test(root.enteredCode)
            highlighted: true
            onClicked: {
                root.connection.respondToPairing(root.enteredCode);
                root.enteredCode = "";
            }
        }

        IslandActionButton {
            visible: root.connection.pairingPrompt === "confirm"
                || root.connection.pairingPrompt === "authorize"
            text: "Rechazar"
            onClicked: root.connection.respondToPairing(false)
        }

        IslandActionButton {
            visible: root.connection.pairingPrompt === "confirm"
                || root.connection.pairingPrompt === "authorize"
            text: "Aceptar"
            highlighted: true
            onClicked: root.connection.respondToPairing(true)
        }
    }
}
