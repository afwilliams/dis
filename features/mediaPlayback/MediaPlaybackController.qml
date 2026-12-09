import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

Scope {
    id: root

    required property bool outputMuted
    required property int outputVolumePercent

    readonly property PwNode outputSink: Pipewire.defaultAudioSink
    readonly property var player: {
        const players = Mpris.players.values;
        const playing = players.find(candidate => candidate.isPlaying);
        return playing
            || players.find(candidate => candidate.dbusName === lastPlayerName)
            || null;
    }
    readonly property bool isPlaying: player?.isPlaying ?? false
    readonly property string trackTitle: player?.trackTitle || player?.identity || "Reproduciendo"
    readonly property string trackArtist: player?.trackArtist || player?.identity || ""
    readonly property string playerIdentity: player?.identity || "Reproductor"
    readonly property bool canGoPrevious: player?.canGoPrevious ?? false
    readonly property bool canGoNext: player?.canGoNext ?? false
    readonly property bool canTogglePlaying: player?.canTogglePlaying ?? false
    readonly property bool outputSilent: outputMuted || outputVolumePercent <= 0
    readonly property bool visualizerActive: isPlaying && !outputSilent
        && peakMonitor.peak > 0.005
    readonly property var visualizerLevels: {
        const peaks = peakMonitor.peaks;
        if (peaks.length === 0)
            return [0, 0, 0, 0];

        const gain = outputVolumePercent / 100;
        const left = Math.max(0, Math.min(1, peaks[0] * gain));
        const right = Math.max(0, Math.min(1, (peaks[1] ?? peaks[0]) * gain));
        return [left * 0.58, left, right, right * 0.58];
    }
    property string lastPlayerName: ""

    function previous(): void {
        if (canGoPrevious)
            player.previous();
    }

    function togglePlaying(): void {
        if (canTogglePlaying)
            player.togglePlaying();
    }

    function next(): void {
        if (canGoNext)
            player.next();
    }

    PwNodePeakMonitor {
        id: peakMonitor

        node: root.outputSink
        enabled: !!root.outputSink && root.isPlaying && !root.outputSilent
    }

    onPlayerChanged: if (player) lastPlayerName = player.dbusName
}
