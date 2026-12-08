import QtQuick
import Quickshell
import Quickshell.Io
import qs.ui.island

IslandSurface {
    id: root

    required property bool active

    readonly property string userName: Quickshell.env("USER")
        || Quickshell.env("LOGNAME") || "Sesión"

    signal lockRequested()
    signal suspendRequested()
    signal endSessionRequested(string action)

    property var pendingAction: null

    implicitWidth: 466
    implicitHeight: contentPadding * 2 + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    function handleEscape(): bool {
        if (!pendingAction)
            return false;

        pendingAction = null;
        return true;
    }

    onActiveChanged: {
        if (!active)
            pendingAction = null;
    }

    FileView {
        id: hostNameFile

        path: "/proc/sys/kernel/hostname"
        printErrors: false
    }

    contentComponent: Column {
        spacing: 6
        enabled: root.active

        Column {
            width: parent.width
            spacing: 2

            Text {
                width: parent.width
                text: root.userName
                color: "#f5f5f5"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }

            Text {
                width: parent.width
                text: hostNameFile.text().trim()
                visible: text.length > 0
                color: "#a8a8a8"
                font.pixelSize: 11
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            visible: root.pendingAction === null

            SessionActionButton {
                text: "Bloquear"
                iconPath: "M8 10 V7 A4 4 0 0 1 16 7 V10 M7 10 H17 Q19 10 19 12 V19 Q19 21 17 21 H7 Q5 21 5 19 V12 Q5 10 7 10 Z M12 14 V17"
                onClicked: root.lockRequested()
            }

            SessionActionButton {
                text: "Suspender"
                iconPath: "M20.8 14.5 A9.1 9.1 0 0 1 9.5 3.2 A9.1 9.1 0 1 0 20.8 14.5 Z"
                onClicked: root.suspendRequested()
            }

            SessionActionButton {
                text: "Cerrar sesión"
                iconPath: "M13 4 H5 V20 H13 M9 12 H21 M17 8 L21 12 L17 16"
                onClicked: root.pendingAction = { action: "logout", label: text }
            }

            SessionActionButton {
                text: "Reiniciar"
                iconPath: "M20 7 A8 8 0 1 0 20 17 M20 3 V8 H15"
                onClicked: root.pendingAction = { action: "reboot", label: text }
            }

            SessionActionButton {
                text: "Apagar"
                iconPath: "M12 3 V12 M7 6 A8 8 0 1 0 17 6"
                onClicked: root.pendingAction = { action: "poweroff", label: text }
            }
        }

        Column {
            width: parent.width
            spacing: 8
            visible: root.pendingAction !== null
            onVisibleChanged: if (visible) cancelButton.forceActiveFocus()

            Text {
                width: parent.width
                text: root.pendingAction ? `¿${root.pendingAction.label}?` : ""
                color: "#f5f5f5"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Text {
                width: parent.width
                text: "Guarda tu trabajo antes de continuar."
                color: "#a8a8a8"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }

            Row {
                anchors.right: parent.right
                spacing: 6

                IslandActionButton {
                    id: cancelButton

                    text: "Cancelar"
                    highlighted: true
                    onClicked: root.pendingAction = null
                }

                IslandActionButton {
                    text: root.pendingAction?.label ?? ""
                    onClicked: {
                        const action = root.pendingAction.action;
                        root.pendingAction = null;
                        root.endSessionRequested(action);
                    }
                }
            }
        }
    }
}
