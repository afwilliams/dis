import QtQuick
import QtMultimedia
import Quickshell

Scope {
    id: root

    readonly property string defaultOutputId: String(mediaDevices.defaultAudioOutput.id).toLowerCase()
    property var pendingOutputPrefixes: []

    function request(devices): void {
        const outputPrefixes = devices
            .filter(device => device.address && /^audio-(headset|headphones|speakers|card)$/.test(device.icon))
            .map(device => `bluez_output.${device.address.replace(/:/g, "_").toLowerCase()}.`);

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
    }

    MediaDevices {
        id: mediaDevices
    }

    SoundEffect {
        id: cue

        source: "../../../assets/sounds/bluetooth-connect.wav"
        volume: 0.45
    }

    Timer {
        id: routeTimeout

        interval: 1500
        onTriggered: root.playPending()
    }
}
