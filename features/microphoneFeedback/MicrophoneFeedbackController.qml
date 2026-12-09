import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Scope {
    id: root

    required property bool suppressed

    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property var audioState: {
        const audio = source?.audio;
        if (!audio)
            return null;

        return {
            source: source,
            muted: audio.muted
        };
    }

    property bool active: false
    property bool muted: false
    property var previousState: null

    function dismiss(): void {
        hideTimer.stop();
        active = false;
    }

    function updateFeedback(): void {
        const previous = previousState;
        const current = audioState;
        previousState = current;
        muted = current?.muted ?? false;

        if (!current || !previous || current.source !== previous.source) {
            dismiss();
            return;
        }

        if (!suppressed && current.muted !== previous.muted) {
            active = true;
            hideTimer.restart();
        }
    }

    onAudioStateChanged: Qt.callLater(updateFeedback)
    onSuppressedChanged: if (suppressed) dismiss()

    PwObjectTracker {
        objects: root.source ? [root.source] : []
    }

    Timer {
        id: hideTimer

        interval: 2000
        onTriggered: root.active = false
    }
}
