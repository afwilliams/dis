import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.features.workspaceContext
import qs.ui.island

IslandSurface {
    id: root

    required property bool active
    required property MediaPlaybackController controller

    signal closeRequested()
    signal playerActivationRequested(var player, var window)

    readonly property string playerAppId: {
        const player = controller.player;
        if (!player)
            return "";

        const applications = DesktopEntries.applications.values;
        const desktopId = player.desktopEntry.replace(/\.desktop$/i, "");
        const identity = player.identity.toLowerCase();
        const entry = (desktopId && DesktopEntries.heuristicLookup(desktopId))
            || (identity && (DesktopEntries.heuristicLookup(identity)
                || applications.find(app => app.name.toLowerCase() === identity)
                || applications.find(app => app.name.toLowerCase().endsWith(` ${identity}`)
                    || app.id.toLowerCase().endsWith(`.${identity}`))));
        return entry?.id || player.identity || desktopId;
    }

    readonly property Toplevel playerWindow: {
        if (!playerAppId)
            return null;

        const appId = playerAppId.toLowerCase();
        const startupClass = DesktopEntries.heuristicLookup(playerAppId)?.startupClass.toLowerCase() ?? "";
        const title = controller.player?.trackTitle.toLowerCase() ?? "";
        const windows = ToplevelManager.toplevels.values.filter(window => {
            const windowAppId = window.appId.toLowerCase();
            return windowAppId && (windowAppId === appId || windowAppId === startupClass);
        });
        return (title && windows.find(window => window.title.toLowerCase().includes(title)))
            || windows.find(window => window.activated) || windows[0] || null;
    }
    readonly property bool canActivatePlayer: (controller.player?.canRaise ?? false) || !!playerWindow

    implicitWidth: 360
    implicitHeight: contentPadding * 2 + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    function activatePlayer(): void {
        if (active && canActivatePlayer)
            playerActivationRequested(controller.player, playerWindow);
    }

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
            id: trackInfo

            width: parent.width
            height: 42
            activeFocusOnTab: root.canActivatePlayer
            Accessible.role: Accessible.Button
            Accessible.name: "Volver a " + root.controller.playerIdentity
            Accessible.ignored: !root.canActivatePlayer

            Keys.onReturnPressed: root.activatePlayer()
            Keys.onEnterPressed: root.activatePlayer()
            Keys.onSpacePressed: root.activatePlayer()
            Accessible.onPressAction: root.activatePlayer()

            Item {
                id: playerIcon

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: appIcon.implicitWidth
                height: appIcon.implicitHeight
                visible: !!root.controller.player

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: "#8fbdff"
                    visible: appIcon.iconSource.length === 0
                }

                WorkspaceAppIcon {
                    id: appIcon

                    anchors.fill: parent
                    appId: root.playerAppId
                    iconSize: 32
                }
            }

            Column {
                anchors {
                    left: playerIcon.visible ? playerIcon.right : parent.left
                    leftMargin: playerIcon.visible ? 8 : 0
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
                    font.underline: activateHover.hovered || trackInfo.activeFocus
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

            HoverHandler {
                id: activateHover

                enabled: root.canActivatePlayer
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                enabled: root.canActivatePlayer
                onTapped: root.activatePlayer()
            }
        }

        Item {
            width: parent.width
            height: visualizer.implicitHeight * visualizer.scale

            MediaPlaybackVisualizer {
                id: visualizer

                anchors.centerIn: parent
                barCount: 16
                scale: 3.5
                controller: root.controller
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
