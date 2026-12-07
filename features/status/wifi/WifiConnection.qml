import QtQml
import Quickshell.Networking

QtObject {
    id: root

    property WifiNetwork network: null
    property bool passwordRequested: false
    property bool forgetRequested: false
    property bool usedSavedProfile: false
    property bool sawConnecting: false
    property string message: ""
    property bool disconnecting: false
    property bool forgetting: false
    readonly property bool busy: timeout.running
    readonly property bool connecting: busy && !disconnecting && !forgetting
    readonly property bool supportsPassword: network?.security === WifiSecurityType.WpaPsk
        || network?.security === WifiSecurityType.Wpa2Psk
        || network?.security === WifiSecurityType.Sae

    function select(target: WifiNetwork): void {
        if (!target || busy || target.connected)
            return;

        network = target;
        message = "";
        usedSavedProfile = false;

        if (target.stateChanging) {
            message = "La conexión a esta red ya está en curso.";
        } else if (target.security === WifiSecurityType.Open
                || (supportsPassword && target.known)) {
            usedSavedProfile = supportsPassword && target.known;
            start();
            target.connect();
        } else if (supportsPassword) {
            passwordRequested = true;
        } else {
            message = "Este tipo de seguridad todavía no es compatible.";
        }
    }

    function submit(password: string): void {
        if (!passwordRequested || !supportsPassword || busy || !password.length)
            return;

        if (network.stateChanging) {
            message = "La conexión a esta red ya está en curso.";
            return;
        }

        if (network.security !== WifiSecurityType.Sae
                && (password.length < 8 || (password.length > 63
                    && !/^[0-9a-fA-F]{64}$/.test(password)))) {
            message = "Usa de 8 a 63 caracteres o una clave hexadecimal de 64.";
            return;
        }

        usedSavedProfile = false;
        start();
        network.connectWithPsk(password);
    }

    function disconnectFrom(target: WifiNetwork): void {
        if (busy || !target?.connected || target.stateChanging)
            return;

        network = target;
        startDisconnect();
    }

    function startDisconnect(): void {
        usedSavedProfile = false;
        disconnecting = true;
        message = "Desconectando…";
        timeout.restart();
        network.disconnect();
    }

    function requestForget(target: WifiNetwork): void {
        if (busy || !target?.known || target.stateChanging)
            return;

        network = target;
        message = "";
        forgetRequested = true;
    }

    function confirmForget(): void {
        if (busy || !forgetRequested || !network?.known || network.stateChanging)
            return;

        forgetting = true;
        if (network.connected)
            startDisconnect();
        else
            removeProfile();
    }

    function removeProfile(): void {
        if (!network?.known) {
            finish();
            return;
        }

        disconnecting = false;
        message = "Olvidando la red…";
        timeout.restart();
        network.forget();
    }

    function cancelForget(): bool {
        if (!forgetRequested)
            return false;

        forgetRequested = false;
        if (!busy)
            message = "";
        return true;
    }

    function dismissForms(): void {
        passwordRequested = false;
        forgetRequested = false;
        usedSavedProfile = false;
    }

    function start(): void {
        sawConnecting = false;
        message = "Conectando…";
        timeout.restart();
    }

    function fail(reason: string): void {
        timeout.stop();
        disconnecting = false;
        forgetting = false;
        message = reason;
        if (usedSavedProfile && supportsPassword)
            passwordRequested = true;
        usedSavedProfile = false;
    }

    function finish(): void {
        timeout.stop();
        disconnecting = false;
        forgetting = false;
        passwordRequested = false;
        forgetRequested = false;
        usedSavedProfile = false;
        message = "";
    }

    function cancelPassword(): bool {
        if (!passwordRequested)
            return false;

        passwordRequested = false;
        if (!connecting)
            message = "";
        return true;
    }

    onNetworkChanged: {
        if (!network && (disconnecting || forgetting)) {
            finish();
        } else if (!network && (passwordRequested || forgetRequested || connecting)) {
            passwordRequested = false;
            forgetRequested = false;
            fail("La red ya no está disponible.");
        }
    }

    property Timer timeout: Timer {
        interval: root.disconnecting || root.forgetting ? 8000 : 45000
        onTriggered: root.fail(root.disconnecting
            ? "No se pudo desconectar la red. Puedes reintentar."
            : root.forgetting ? "No se pudo olvidar la red. Puedes reintentar."
                : "La conexión tardó demasiado. Puedes reintentar.")
    }

    property Connections networkEvents: Connections {
        target: root.network

        function onConnectedChanged(): void {
            if (!root.disconnecting && !root.forgetting && !root.forgetRequested
                    && root.network?.connected)
                root.finish();
        }

        function onKnownChanged(): void {
            if (!root.network?.known && !root.disconnecting
                    && (root.forgetting || root.forgetRequested))
                root.finish();
        }

        function onConnectionFailed(reason): void {
            if (!root.connecting)
                return;

            if (reason === ConnectionFailReason.NoSecrets) {
                root.fail("NetworkManager no pudo obtener una contraseña válida.");
            } else if (reason === ConnectionFailReason.WifiNetworkLost) {
                root.fail("La red ya no está disponible.");
            } else {
                root.fail("No se pudo conectar a la red.");
            }
        }

        function onStateChanged(): void {
            if (root.disconnecting) {
                if (root.network.state === ConnectionState.Disconnected) {
                    if (root.forgetting)
                        root.removeProfile();
                    else
                        root.finish();
                }
                return;
            }

            if (!root.connecting)
                return;

            if (root.network.state === ConnectionState.Connecting) {
                root.sawConnecting = true;
            } else if (root.sawConnecting
                    && root.network.state === ConnectionState.Disconnected) {
                const target = root.network;
                Qt.callLater(() => {
                    if (root.connecting && root.network === target
                            && target?.state === ConnectionState.Disconnected)
                        root.fail("No se pudo conectar a la red.");
                });
            }
        }
    }
}
