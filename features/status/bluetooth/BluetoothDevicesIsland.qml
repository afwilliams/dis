import QtQuick
import Quickshell.Bluetooth
import qs.ui.island

IslandSurface {
    id: root

    required property bool active

    signal closeRequested()

    property bool showingDetails: false
    property bool showingForgetConfirmation: false
    property real bodyOpacity: 1
    property bool powerOffPending: false

    readonly property bool adapterTransitioning: discovery.adapter?.state === BluetoothAdapterState.Enabling
        || discovery.adapter?.state === BluetoothAdapterState.Disabling
    readonly property bool adapterBlocked: discovery.adapter?.state === BluetoothAdapterState.Blocked
    readonly property bool canToggleAdapter: discovery.available
        && !adapterTransitioning && !adapterBlocked && !powerOffPending
    readonly property bool canToggleDiscoverable: discovery.available
        && discovery.enabled && !adapterTransitioning && !adapterBlocked
        && !powerOffPending

    implicitWidth: 360
    implicitHeight: contentPadding * 2 + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    function handleEscape(): bool {
        return connectionController.back();
    }

    onActiveChanged: {
        if (!active) {
            bodyTransition.stop();
            if (connectionController.pairingActive)
                connectionController.cancelPairing();
        }
    }

    BluetoothConnection {
        id: connectionController

        onDetailsRequestedChanged: root.updateDisplayedView()
        onForgetRequestedChanged: root.updateDisplayedView()
    }

    function updateDisplayedView(): void {
        if (active && (showingDetails !== connectionController.detailsRequested
                || showingForgetConfirmation !== connectionController.forgetRequested))
            bodyTransition.restart();
    }

    function setBluetoothEnabled(enabled: bool): void {
        if (!canToggleAdapter)
            return;

        if (enabled) {
            discovery.adapter.enabled = true;
            return;
        }

        powerOffPending = true;
        if (discovery.adapter.discovering)
            powerOffTimeout.restart();
        else
            finishBluetoothPowerOff();
    }

    function setBluetoothDiscoverable(discoverable: bool): void {
        if (!canToggleDiscoverable)
            return;

        discovery.adapter.discoverable = discoverable;
    }

    function finishBluetoothPowerOff(): void {
        if (!powerOffPending || !discovery.adapter)
            return;

        powerOffTimeout.stop();
        discovery.adapter.enabled = false;
        powerOffPending = false;
    }

    BluetoothDiscovery {
        id: discovery

        active: root.active && !connectionController.pairingActive
            && !root.powerOffPending
    }

    Connections {
        target: discovery.adapter

        function onDiscoveringChanged(): void {
            if (root.powerOffPending && !discovery.adapter?.discovering)
                root.finishBluetoothPowerOff();
        }
    }

    Timer {
        id: powerOffTimeout

        interval: 1200
        onTriggered: root.finishBluetoothPowerOff()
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
            script: {
                root.showingDetails = connectionController.detailsRequested;
                root.showingForgetConfirmation = connectionController.forgetRequested;
            }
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
        spacing: 4
        clip: true

        Item {
            width: parent.width
            height: 20

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Bluetooth"
                color: "#f5f5f5"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                id: closeIcon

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
                    enabled: root.active
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }

        }

        BluetoothToggleRow {
            width: parent.width
            label: "Bluetooth activado"
            checked: discovery.enabled
            switchEnabled: root.canToggleAdapter
            description: root.powerOffPending ? "Deteniendo la búsqueda antes de apagar Bluetooth."
                : !discovery.available ? "Bluetooth no está disponible."
                : root.adapterBlocked ? "Bluetooth está bloqueado por el sistema."
                : root.adapterTransitioning ? "Cambiando el estado del adaptador."
                : "Enciende o apaga el adaptador Bluetooth y todos sus dispositivos."
            onRequestedEnabled: enabled => root.setBluetoothEnabled(enabled)
        }

        BluetoothToggleRow {
            width: parent.width
            label: "Visible para otros dispositivos"
            checked: discovery.adapter?.discoverable ?? false
            switchEnabled: root.canToggleDiscoverable
            description: !discovery.enabled
                ? "Enciende Bluetooth para cambiar la visibilidad."
                : "Permite que otros dispositivos encuentren este equipo. BlueZ puede ocultarlo cuando venza su temporizador."
            onRequestedEnabled: enabled => root.setBluetoothDiscoverable(enabled)
        }

        Column {
            width: parent.width
            spacing: 4
            opacity: root.bodyOpacity
            enabled: root.active && !bodyTransition.running

            Loader {
                width: parent.width
                active: root.showingDetails
                visible: active

                sourceComponent: root.showingForgetConfirmation
                    ? forgetConfirmationComponent : deviceDetailsComponent
            }

            Component {
                id: deviceDetailsComponent

                BluetoothDeviceDetails {
                    connection: connectionController
                }
            }

            Component {
                id: forgetConfirmationComponent

                BluetoothForgetConfirmation {
                    connection: connectionController
                }
            }

            BluetoothDeviceList {
                id: connectedList

                width: parent.width
                visible: !root.showingDetails && count > 0
                model: discovery.connectedDevices
                active: root.active

                delegate: BluetoothDeviceRow {
                    required property var modelData

                    width: connectedList.width - 8
                    height: connectedList.rowHeight
                    device: modelData
                    connected: true
                    connection: connectionController
                    statusText: connectionController.device === modelData
                        ? connectionController.rowStatusText : "Conectado"
                    actionsEnabled: connectionController.device === modelData
                        ? connectionController.canDisconnect
                        : !connectionController.busy
                            && modelData.state !== BluetoothDeviceState.Disconnecting
                    onForgetRequested: {
                        connectionController.requestForget(modelData, false);
                    }
                }
            }

            Item {
                width: parent.width
                height: 20
                visible: !root.showingDetails

                Text {
                    anchors {
                        left: parent.left
                        verticalCenter: parent.verticalCenter
                    }

                    width: parent.width - 36
                    text: discovery.pausedForKeyboard
                        ? "Dispositivos cercanos · Búsqueda pausada"
                        : discovery.scanComplete
                            ? "Dispositivos cercanos · Búsqueda finalizada"
                            : "Dispositivos cercanos"
                    color: "#b8b8b8"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

                IslandRefreshButton {
                    anchors {
                        right: parent.right
                        rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }

                    height: parent.height
                    text: "Volver a buscar dispositivos"
                    enabled: discovery.canReload
                    onClicked: discovery.reload()
                }
            }

            Item {
                width: parent.width
                height: discovery.enabled && (!discovery.failed || discovery.devices.count > 0)
                    ? nearbyList.capacityHeight
                    : 30
                visible: !root.showingDetails

                Text {
                    anchors.fill: parent
                    visible: discovery.devices.count === 0
                    text: !discovery.available ? "Bluetooth no disponible"
                        : root.adapterBlocked ? "Bluetooth bloqueado por el sistema"
                        : !discovery.enabled ? "Bluetooth apagado"
                        : discovery.pausedForKeyboard ? "Pulsa ↻ para volver a buscar"
                        : discovery.scanComplete ? "Búsqueda finalizada · pulsa ↻ para actualizar"
                        : discovery.failed ? "No se pudo iniciar la búsqueda"
                        : "Buscando dispositivos…"
                    color: "#b8b8b8"
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                BluetoothDeviceList {
                    id: nearbyList

                    anchors.fill: parent
                    visible: discovery.devices.count > 0
                    model: discovery.devices
                    active: root.active

                    delegate: BluetoothDeviceRow {
                        required property string path

                        width: nearbyList.width - 8
                        height: nearbyList.rowHeight
                        device: discovery.deviceForPath(path)
                        selectable: !connectionController.busy
                        onSelected: connectionController.inspect(device)
                    }
                }
            }
        }
    }
}
