import QtQuick
import qs.ui.island

IslandSurface {
    id: root

    required property bool active
    required property MediaPlaybackController controller

    signal closeRequested()

    implicitWidth: 360
    implicitHeight: contentPadding * 2 + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    contentComponent: Column {
        spacing: 8
        enabled: root.active

        Item {
            width: parent.width
            height: 20

            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }

                text: "Reproducción"
                color: "#f5f5f5"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                text: "×"
                color: closeArea.containsMouse ? "#f5f5f5" : "#777777"
                font.pixelSize: 16

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        Item {
            width: parent.width
            height: 42

            Column {
                anchors {
                    left: parent.left
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                spacing: 3

                Text {
                    width: parent.width
                    text: root.controller.trackTitle || "Sin título"
                    color: "#f5f5f5"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }

                Text {
                    width: parent.width
                    text: [root.controller.trackArtist, root.controller.playerIdentity]
                        .filter(value => value).join(" · ")
                    color: "#a8a8a8"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            IslandActionButton {
                width: 42
                text: "⏮"
                enabled: root.controller.canGoPrevious
                Accessible.name: "Pista anterior"
                onClicked: root.controller.previous()
            }

            IslandActionButton {
                width: 48
                text: root.controller.isPlaying ? "Ⅱ" : "▶"
                enabled: root.controller.canTogglePlaying
                Accessible.name: root.controller.isPlaying ? "Pausar" : "Reproducir"
                highlighted: true
                onClicked: root.controller.togglePlaying()
            }

            IslandActionButton {
                width: 42
                text: "⏭"
                enabled: root.controller.canGoNext
                Accessible.name: "Siguiente pista"
                onClicked: root.controller.next()
            }
        }
    }
}
