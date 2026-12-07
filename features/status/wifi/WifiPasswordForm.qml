import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.ui.island

ColumnLayout {
    id: root

    required property string networkName
    required property bool panelActive
    required property bool connecting
    required property string message

    signal submitted(string password)
    signal cancelled()

    spacing: 8

    function submit(): void {
        if (connectButton.enabled)
            root.submitted(passwordField.text);
    }

    onConnectingChanged: {
        if (connecting) {
            passwordField.clear();
            reveal.checked = false;
        } else {
            passwordField.forceActiveFocus();
        }
    }

    onEnabledChanged: {
        if (enabled)
            passwordField.forceActiveFocus();
    }

    onPanelActiveChanged: {
        if (!panelActive) {
            passwordField.clear();
            reveal.checked = false;
        }
    }

    Text {
        Layout.fillWidth: true
        text: `Conectar a «${root.networkName}»`
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: "#f5f5f5"
        font.pixelSize: 12
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        TextField {
            id: passwordField

            Layout.fillWidth: true
            Layout.preferredHeight: 32
            readOnly: root.connecting
            placeholderText: "Contraseña"
            Accessible.name: placeholderText
            echoMode: reveal.checked ? TextInput.Normal : TextInput.Password
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                | Qt.ImhNoAutoUppercase
            selectByMouse: true
            color: "#f5f5f5"
            placeholderTextColor: "#a0a0a0"
            selectionColor: "#35577d"
            font.pixelSize: 12
            onAccepted: root.submit()

            background: Rectangle {
                radius: 7
                color: "#171717"
                border.color: passwordField.activeFocus ? "#7194c7" : "#353535"
            }
        }

        IslandActionButton {
            id: reveal

            text: checked ? "Ocultar" : "Mostrar"
            checkable: true
            enabled: !root.connecting
        }
    }

    Text {
        Layout.fillWidth: true
        visible: root.message.length > 0
        text: root.message
        color: root.connecting ? "#b8b8b8" : "#ff9b94"
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: 6

        IslandActionButton {
            text: "Cancelar"
            onClicked: root.cancelled()
        }

        IslandActionButton {
            id: connectButton

            text: "Conectar"
            enabled: !root.connecting && passwordField.length > 0
            highlighted: true
            onClicked: root.submit()
        }
    }
}
