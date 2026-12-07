import QtQuick
import QtQuick.Controls
import qs.ui.island

IslandSurface {
    id: root

    required property bool active
    required property WifiConnection connection

    signal closeRequested()

    readonly property int rowHeight: 64
    readonly property int rowSpacing: 4
    readonly property int maxVisibleRows: 3
    readonly property int nearbyCount: wifi.nearbyNetworks.length
    readonly property bool canSearch: wifi.available && wifi.wifiOn
    readonly property bool scrollable: nearbyCount > maxVisibleRows
    readonly property int scrollbarInset: canSearch ? 8 : 0
    readonly property int nearbyHeight: canSearch
        ? maxVisibleRows * (rowHeight + rowSpacing) - rowSpacing
        : 30
    readonly property string targetView: connection.forgetRequested ? "forget"
        : connection.passwordRequested ? "password" : "list"
    property string displayedView: "list"
    readonly property bool showingList: displayedView === "list"
    property real bodyOpacity: 1

    implicitWidth: 360
    implicitHeight: contentPadding * 2 + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    function handleEscape(): bool {
        return connection.cancelForget() || connection.cancelPassword();
    }

    function updateBody(): void {
        if (active && (displayedView !== targetView || bodyOpacity < 1))
            bodyTransition.restart();
    }

    onTargetViewChanged: updateBody()

    onActiveChanged: {
        if (active) {
            updateBody();
        } else {
            bodyTransition.stop();
            connection.dismissForms();
        }
    }

    WifiNearbyNetworks {
        id: wifi

        active: true
    }

    Timer {
        id: initialSearch

        interval: 4000
        running: root.active && root.showingList && root.canSearch
            && root.nearbyCount === 0
    }

    SequentialAnimation {
        id: bodyTransition

        NumberAnimation {
            target: root
            property: "bodyOpacity"
            to: 0
            duration: 95
            easing.type: Easing.InOutQuad
        }

        ScriptAction {
            script: root.displayedView = root.targetView
        }

        PauseAnimation {
            duration: 75
        }

        NumberAnimation {
            target: root
            property: "bodyOpacity"
            to: 1
            duration: 180
            easing.type: Easing.InOutQuad
        }
    }

    contentComponent: Column {
        spacing: root.rowSpacing
        clip: true

        Item {
            width: parent.width
            height: 20

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Wi‑Fi"
                color: "#f5f5f5"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            IslandRefreshButton {
                anchors {
                    right: closeLabel.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }

                height: parent.height
                visible: root.showingList
                text: "Volver a buscar redes"
                enabled: root.active && wifi.canRescan && !connection.busy
                onClicked: wifi.rescan()
            }

            Text {
                id: closeLabel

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

        Column {
            width: parent.width
            spacing: root.rowSpacing
            opacity: root.bodyOpacity
            enabled: root.active && !bodyTransition.running

            Loader {
                width: parent.width
                active: !root.showingList
                visible: active
                sourceComponent: root.displayedView === "forget" ? forgetForm : passwordForm
            }

            Component {
                id: passwordForm

                WifiPasswordForm {
                    networkName: connection.network?.name ?? ""
                    panelActive: root.active
                    connecting: connection.connecting
                    message: connection.message
                    onSubmitted: password => connection.submit(password)
                    onCancelled: connection.cancelPassword()
                }
            }

            Component {
                id: forgetForm

                WifiForgetForm {
                    networkName: connection.network?.name ?? ""
                    connected: connection.network?.connected ?? false
                    busy: connection.busy
                    message: connection.message
                    onConfirmed: connection.confirmForget()
                    onCancelled: connection.cancelForget()
                }
            }

            WifiNetworkRow {
                width: parent.width - root.scrollbarInset
                height: root.rowHeight
                visible: root.showingList && wifi.connected
                network: wifi.connectedNetwork
                current: true
                actionsEnabled: !connection.busy && !network?.stateChanging
                disconnecting: connection.disconnecting
                onDisconnectRequested: connection.disconnectFrom(network)
                onForgetRequested: connection.requestForget(network)
            }

            Text {
                width: parent.width
                height: Math.max(16, implicitHeight)
                visible: root.showingList
                text: connection.message || (wifi.rescanFailed
                    ? "Redes cercanas · No se pudo iniciar la búsqueda"
                    : "Redes cercanas")
                color: "#b8b8b8"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                verticalAlignment: Text.AlignVCenter
            }

            Item {
                width: parent.width
                height: root.nearbyHeight
                visible: root.showingList

                Text {
                    anchors.fill: parent
                    visible: root.nearbyCount === 0
                    text: !wifi.available ? "Wi‑Fi no disponible"
                        : !wifi.wifiOn ? "Wi‑Fi apagado"
                        : initialSearch.running ? "Buscando redes…"
                        : "No se detectan otras redes"
                    color: "#b8b8b8"
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Flickable {
                    anchors.fill: parent
                    visible: root.nearbyCount > 0
                    contentWidth: width
                    contentHeight: networkRows.height
                    clip: true
                    interactive: root.scrollable
                    boundsBehavior: Flickable.StopAtBounds
                    flickableDirection: Flickable.VerticalFlick

                    ScrollBar.vertical: ScrollBar {
                        width: 4
                        padding: 0
                        policy: root.scrollable
                            ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff

                        contentItem: Rectangle {
                            radius: 2
                            color: "#7194c7"
                        }
                    }

                    Column {
                        id: networkRows

                        width: parent.width - root.scrollbarInset
                        spacing: root.rowSpacing

                        Repeater {
                            model: wifi.nearbyNetworks

                            WifiNetworkRow {
                                required property var modelData

                                width: networkRows.width
                                height: root.rowHeight
                                network: modelData
                                actionsEnabled: !connection.busy && !network?.stateChanging
                                selectable: actionsEnabled
                                onSelected: connection.select(modelData)
                                onForgetRequested: connection.requestForget(modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
