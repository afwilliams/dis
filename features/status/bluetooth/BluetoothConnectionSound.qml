import QtQuick
import QtMultimedia
import Quickshell

Scope {
    id: root

    readonly property string defaultOutputId: String(mediaDevices.defaultAudioOutput?.id ?? "").toLowerCase()
    property var pendingOutputPrefixes: []
    property var disconnectedOutputPrefixes: []

    function bluetoothOutputPrefix(address): string {
        return `bluez_output.${address.replace(/:/g, "_").toLowerCase()}.`;
    }

    function request(devices): void {
        const outputPrefixes = devices
            .filter(device => device.address && /^audio-(headset|headphones|speakers|card)$/.test(device.icon))
            .map(device => bluetoothOutputPrefix(device.address));

        if (outputPrefixes.length === 0) {
            play();
            return;
        }

        pendingOutputPrefixes = outputPrefixes;
        if (defaultMatchesPending())
            playPending();
        else
            routeTimeout.restart();
    }

    function requestDisconnect(addresses): void {
        disconnectedOutputPrefixes = disconnectedOutputPrefixes.concat(
            addresses.filter(address => address).map(address => bluetoothOutputPrefix(address))
        );
        if (canPlayDisconnect())
            playDisconnect();
        else
            disconnectRouteTimeout.start();
    }

    function canPlayDisconnect(): bool {
        return defaultOutputId !== ""
            && !disconnectedOutputPrefixes.some(prefix => defaultOutputId.startsWith(prefix));
    }

    function playDisconnect(): void {
        disconnectRouteTimeout.stop();
        disconnectedOutputPrefixes = [];
        disconnectCue.audioDevice = mediaDevices.defaultAudioOutput;
        disconnectCue.play();
    }

    function defaultMatchesPending(): bool {
        return pendingOutputPrefixes.some(prefix => defaultOutputId.startsWith(prefix));
    }

    function play(): void {
        cue.audioDevice = mediaDevices.defaultAudioOutput;
        cue.play();
    }

    function playPending(): void {
        routeTimeout.stop();
        pendingOutputPrefixes = [];
        play();
    }

    onDefaultOutputIdChanged: {
        if (routeTimeout.running && defaultMatchesPending())
            playPending();
        if (disconnectRouteTimeout.running && canPlayDisconnect())
            playDisconnect();
    }

    MediaDevices {
        id: mediaDevices
    }

    SoundEffect {
        id: cue

        source: "../../../assets/sounds/bluetooth-connect.wav"
        volume: 0.45
    }

    SoundEffect {
        id: disconnectCue

        source: "../../../assets/sounds/bluetooth-disconnect.wav"
        volume: 0.45
    }

    Timer {
        id: routeTimeout

        interval: 1500
        onTriggered: root.playPending()
    }

    Timer {
        id: disconnectRouteTimeout

        interval: 1500
        onTriggered: root.disconnectedOutputPrefixes = []
    }
}
