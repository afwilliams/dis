import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Scope {
    id: root

    required property bool suppressed

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property var audioState: {
        const audio = sink?.audio;
        if (!audio || audio.volumes.length === 0)
            return null;

        return {
            sink: sink,
            volumePercent: Math.round(audio.volume * 100),
            muted: audio.muted
        };
    }
    readonly property int volumePercent: audioState?.volumePercent ?? 0
    readonly property bool muted: audioState?.muted ?? false

    property bool active: false
    property var previousState: null

    function dismiss(): void {
        hideTimer.stop();
        active = false;
    }

    function updateFeedback(): void {
        const previous = previousState;
        const current = audioState;
        previousState = current;

        if (!current || !previous || current.sink !== previous.sink) {
            dismiss();
            return;
        }

        if (!suppressed && (current.volumePercent !== previous.volumePercent
                || current.muted !== previous.muted)) {
            active = true;
            hideTimer.restart();
        }
    }

    onAudioStateChanged: Qt.callLater(updateFeedback)
    onSuppressedChanged: if (suppressed) dismiss()

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    Timer {
        id: hideTimer

        interval: 2000
        onTriggered: root.active = false
    }
}
