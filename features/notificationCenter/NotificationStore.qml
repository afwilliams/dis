import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    readonly property alias model: notifications
    readonly property int count: notifications.count
    property int pendingCount: 0

    function decodeNotification(payload: string): var {
        try {
            return JSON.parse(decodeURIComponent(payload));
        } catch (error) {
            console.warn("Could not decode notification:", error);
            return null;
        }
    }

    function indexForId(notificationId: int): int {
        for (let index = 0; index < notifications.count; index++) {
            if (notifications.get(index).notificationId === notificationId)
                return index;
        }

        return -1;
    }

    function receive(payload: string): void {
        const notification = decodeNotification(payload);

        if (!notification)
            return;

        const existingIndex = indexForId(notification.notificationId);
        const replacedIndex = notification.replacesId > 0
            ? indexForId(notification.replacesId)
            : -1;
        const index = existingIndex >= 0 ? existingIndex : replacedIndex;

        if (index >= 0)
            notifications.remove(index);

        notifications.insert(0, notification);

        while (notifications.count > 50)
            notifications.remove(notifications.count - 1);
    }

    function remove(notificationId: int): void {
        const index = indexForId(notificationId);

        if (index >= 0)
            notifications.remove(index);
    }

    function dismiss(notificationId: int): void {
        remove(notificationId);
        Quickshell.execDetached([
            "/home/neo/zion/dis/scripts/dis-notification-event",
            "close",
            notificationId.toString()
        ]);
    }

    function clearAll(): void {
        notifications.clear();
        Quickshell.execDetached([
            "/home/neo/zion/dis/scripts/dis-notification-event",
            "clear"
        ]);
    }

    function reconcileCount(nextCount: int): void {
        pendingCount = Math.max(0, nextCount);

        if (pendingCount === 0 && notifications.count > 0) {
            notifications.clear();
            Quickshell.execDetached([
                "/home/neo/zion/dis/scripts/dis-notification-event",
                "reset"
            ]);
        }
    }

    ListModel {
        id: notifications
    }

    Process {
        command: [
            "/home/neo/zion/dis/scripts/dis-notification-event",
            "list"
        ]
        running: true

        stdout: SplitParser {
            onRead: data => root.receive(data)
        }
    }

    Process {
        id: closeMonitor

        command: [
            "/home/neo/zion/dis/scripts/dis-notification-event",
            "watch"
        ]
        running: true

        stdout: SplitParser {
            onRead: data => root.remove(Number(data))
        }

        onExited: closeMonitorRestart.restart()
    }

    Timer {
        id: closeMonitorRestart

        interval: 1000
        onTriggered: closeMonitor.running = true
    }
}
