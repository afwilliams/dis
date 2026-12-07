import QtQml
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

QtObject {
    id: root

    property BluetoothDevice device: null
    property bool detailsRequested: false
    property bool forgetRequested: false
    property bool forgetReturnsToDetails: false
    property bool disconnecting: false
    property bool disconnectingForForget: false
    property bool forgetting: false
    property bool pairingActive: false
    property bool pairingCancelRequested: false
    property bool pairingTimedOut: false
    property string pairingPrompt: ""
    property string pairingCode: ""
    property int pairingEntered: 0
    property string errorMessage: ""

    readonly property bool busy: connectionTimeout.running || pairingActive
    readonly property bool available: device?.adapter?.enabled ?? false
    readonly property bool connecting: !pairingActive
        && (device?.state === BluetoothDeviceState.Connecting
            || (busy && !disconnecting && !forgetting))
    readonly property bool canDisconnect: !!device?.connected && !busy
        && device?.state !== BluetoothDeviceState.Disconnecting
    readonly property bool canConnect: detailsRequested && available
        && ((device?.paired ?? false) || (device?.bonded ?? false))
        && !(device?.blocked ?? true) && !busy
        && device?.state === BluetoothDeviceState.Disconnected
    readonly property bool canPair: detailsRequested && available
        && !(device?.paired ?? false) && !(device?.bonded ?? false)
        && !(device?.blocked ?? true) && !busy
    readonly property string rowStatusText: disconnecting
        ? "Desconectando…" : device?.connected ? "Conectado" : ""

    readonly property string statusText: !available ? "No disponible"
        : disconnecting ? "Desconectando…"
        : device.connected ? "Conectado"
        : device.blocked ? "Bloqueado"
        : pairingActive ? pairingPrompt === "canceling" ? "Cancelando emparejamiento…"
            : "Emparejando…"
        : connecting ? "Conectando…"
        : device.paired || device.bonded ? "Emparejado · Desconectado" : "Sin emparejar"

    readonly property string message: errorMessage || (!available
        ? "El dispositivo ya no está disponible o Bluetooth está apagado."
        : device.blocked ? "Este dispositivo está bloqueado en el sistema."
        : !device.paired && !device.bonded && !pairingActive
            ? "Este dispositivo todavía no está emparejado."
        : errorMessage)

    function startOperation(timeoutMs: int): void {
        connectionTimeout.interval = timeoutMs;
        connectionTimeout.restart();
    }

    function finishDisconnect(): void {
        connectionTimeout.stop();
        disconnecting = false;
        errorMessage = "";
    }

    function finishForget(): void {
        connectionTimeout.stop();
        disconnecting = false;
        disconnectingForForget = false;
        forgetting = false;
        forgetRequested = false;
        detailsRequested = false;
        errorMessage = "";
    }

    function failOperation(message: string): void {
        connectionTimeout.stop();
        const wasForgetting = forgetting || disconnectingForForget;
        disconnecting = false;
        disconnectingForForget = false;
        forgetting = false;
        errorMessage = message;

        if (wasForgetting)
            forgetRequested = true;
    }

    function inspect(target: BluetoothDevice): void {
        if (!target || target.connected || busy)
            return;

        device = target;
        errorMessage = "";
        detailsRequested = true;
    }

    function back(): bool {
        if (pairingActive) {
            cancelPairing();
            return true;
        }

        if (forgetRequested) {
            if (busy)
                return true;

            forgetRequested = false;
            detailsRequested = forgetReturnsToDetails;
            errorMessage = "";
            return true;
        }

        if (!detailsRequested)
            return false;

        detailsRequested = false;
        return true;
    }

    function connectSelected(): void {
        if (!canConnect)
            return;

        errorMessage = "";
        startOperation(30000);
        device.connect();
    }

    function pairSelected(): void {
        if (!canPair)
            return;

        errorMessage = "";
        pairingPrompt = "pairing";
        pairingCode = "";
        pairingEntered = 0;
        pairingCancelRequested = false;
        pairingTimedOut = false;
        pairingActive = true;
        pairingTimeout.restart();
        pairingProcess.command = [
            "python3", Quickshell.shellPath("scripts/dis-bluetooth-pair"),
            device.dbusPath
        ];
        pairingProcess.running = true;
    }

    function respondToPairing(value): void {
        if (!pairingActive)
            return;

        errorMessage = "";
        pairingProcess.write(JSON.stringify({
            action: "respond",
            prompt: pairingPrompt,
            value: value
        }) + "\n");
        pairingPrompt = "pairing";
        pairingCode = "";
    }

    function cancelPairing(): void {
        if (!pairingActive || pairingCancelRequested)
            return;

        pairingCancelRequested = true;
        pairingPrompt = "canceling";
        pairingProcess.write(JSON.stringify({ action: "cancel" }) + "\n");
    }

    function finishPairing(success: bool, message: string): void {
        pairingTimeout.stop();
        pairingActive = false;
        pairingPrompt = "";
        pairingCode = "";
        pairingEntered = 0;

        if (pairingTimedOut)
            errorMessage = "El emparejamiento tardó demasiado. Comprueba que el dispositivo esté listo y vuelve a intentarlo.";
        else if (success || pairingCancelRequested)
            errorMessage = "";
        else
            errorMessage = message || "No se pudo emparejar el dispositivo.";

        pairingCancelRequested = false;
        pairingTimedOut = false;
    }

    function handlePairingEvent(line: string): void {
        let event;
        try {
            event = JSON.parse(line);
        } catch (error) {
            return;
        }

        if (event.event === "prompt") {
            pairingPrompt = event.prompt;
            pairingCode = event.code ?? "";
            pairingEntered = Number(event.entered ?? 0);
        } else if (event.event === "input_error") {
            errorMessage = event.message ?? "La respuesta no es válida.";
        } else if (event.event === "success") {
            finishPairing(true, "");
        } else if (event.event === "error") {
            finishPairing(false, event.message ?? "");
        } else if (event.event === "cancelled") {
            finishPairing(false, "");
        }
    }

    function disconnectFrom(target: BluetoothDevice): void {
        if (!target?.connected || busy
                || target.state === BluetoothDeviceState.Disconnecting)
            return;

        device = target;
        errorMessage = "";
        disconnecting = true;
        startOperation(10000);
        target.disconnect();
    }

    function requestForget(target: BluetoothDevice, returnToDetails: bool): void {
        if (!target || busy || (!target.paired && !target.bonded))
            return;

        device = target;
        errorMessage = "";
        forgetReturnsToDetails = returnToDetails;
        forgetRequested = true;
        detailsRequested = true;
    }

    function confirmForget(): void {
        if (!forgetRequested || busy || !device
                || (!device.paired && !device.bonded))
            return;

        errorMessage = "";
        if (device.connected) {
            disconnecting = true;
            disconnectingForForget = true;
            startOperation(10000);
            device.disconnect();
            return;
        }

        forgetDevice();
    }

    function forgetDevice(): void {
        if (!device || (!device.paired && !device.bonded)) {
            finishForget();
            return;
        }

        forgetting = true;
        disconnecting = false;
        disconnectingForForget = false;
        startOperation(8000);
        device.forget();
    }

    function cancelForget(): void {
        if (busy)
            return;

        forgetRequested = false;
        detailsRequested = forgetReturnsToDetails;
        errorMessage = "";
    }

    onAvailableChanged: {
        if (!available && pairingActive)
            cancelPairing();
        else if (!available && connectionTimeout.running)
            failOperation("Bluetooth dejó de estar disponible.");
    }

    onDeviceChanged: {
        if (!device && forgetting)
            finishForget();
    }

    property Timer connectionTimeout: Timer {
        interval: 30000
        onTriggered: root.failOperation(root.disconnecting
            ? root.disconnectingForForget
                ? "No se pudo desconectar el dispositivo."
                : "No se pudo desconectar el dispositivo."
            : root.forgetting
                ? "No se pudo olvidar el dispositivo."
                : "La conexión tardó demasiado.")
    }

    property Timer pairingTimeout: Timer {
        interval: 130000
        onTriggered: {
            root.pairingTimedOut = true;
            root.cancelPairing();
        }
    }

    property Process pairingProcess: Process {
        command: []
        stdinEnabled: true

        stdout: SplitParser {
            onRead: line => root.handlePairingEvent(line)
        }

        onExited: (exitCode, exitStatus) => {
            if (root.pairingActive) {
                root.finishPairing(false, exitCode === 0 && exitStatus === 0
                    ? "" : "El proceso de emparejamiento terminó inesperadamente.");
            }
        }
    }

    property Connections deviceEvents: Connections {
        target: root.device

        function onConnectedChanged(): void {
            if (!root.device)
                return;

            if (root.device.connected && root.connecting) {
                root.connectionTimeout.stop();
                root.disconnecting = false;
                root.disconnectingForForget = false;
                root.errorMessage = "";
                root.back();
                return;
            }

            if (!root.device.connected && root.disconnecting) {
                if (root.disconnectingForForget)
                    root.forgetDevice();
                else
                    root.finishDisconnect();
            }
        }

        function onPairedChanged(): void {
            if (root.forgetting && !root.device?.paired && !root.device?.bonded)
                root.finishForget();
        }

        function onBondedChanged(): void {
            if (root.forgetting && !root.device?.paired && !root.device?.bonded)
                root.finishForget();
        }

        function onStateChanged(): void {
            if (!root.device)
                return;

            if (root.connecting
                    && root.device.state === BluetoothDeviceState.Disconnected) {
                root.failOperation(
                    "No se pudo conectar. Comprueba que el dispositivo esté encendido y cerca."
                );
            } else if (root.disconnecting
                    && root.device.state === BluetoothDeviceState.Connected) {
                root.failOperation("No se pudo desconectar el dispositivo.");
            } else if (root.disconnecting
                    && root.device.state === BluetoothDeviceState.Disconnected) {
                if (root.disconnectingForForget)
                    root.forgetDevice();
                else
                    root.finishDisconnect();
            }
        }
    }
}
