import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    required property bool suppressed

    property bool active: false
    property int brightnessPercent: 0
    property string deviceName: ""
    property int lastLevel: -1
    property bool refreshPending: false

    function dismiss(): void {
        hideTimer.stop();
        active = false;
    }

    function refresh(): void {
        if (brightnessQuery.running) {
            refreshPending = true;
            return;
        }

        refreshPending = false;
        brightnessQuery.running = true;
    }

    function readBrightness(output: string): void {
        const [device, deviceClass, raw, , maximum] = output.trim().split(",");
        const level = Number(raw);
        const maxLevel = Number(maximum);
        if (!device || deviceClass !== "backlight" || !Number.isFinite(level)
                || !Number.isFinite(maxLevel) || maxLevel <= 0) {
            deviceName = "";
            lastLevel = -1;
            dismiss();
            return;
        }

        const changed = deviceName === device && lastLevel !== level;
        deviceName = device;
        lastLevel = level;
        brightnessPercent = Math.round(100 * level / maxLevel);

        if (changed && !suppressed) {
            active = true;
            hideTimer.restart();
        }
    }

    onSuppressedChanged: if (suppressed) dismiss()

    Process {
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        running: true
        onStarted: root.refresh()

        stdout: SplitParser {
            onRead: line => {
                if (/^KERNEL\[[^\]]+\]\s+(change|add|remove)\s+/.test(line))
                    root.refresh();
            }
        }
    }

    Process {
        id: brightnessQuery

        command: ["brightnessctl", "-c", "backlight", "-m", "info"]
        stdout: StdioCollector { id: brightnessOutput }

        onExited: (exitCode, exitStatus) => {
            root.readBrightness(exitCode === 0 && exitStatus === 0 ? brightnessOutput.text : "");
            if (root.refreshPending)
                Qt.callLater(root.refresh);
        }
    }

    Timer {
        id: hideTimer

        interval: 2000
        onTriggered: root.active = false
    }
}
