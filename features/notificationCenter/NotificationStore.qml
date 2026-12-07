import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Scope {
    id: root

    signal received(string payload)
    signal removed(int notificationId)

    readonly property alias model: notifications
    readonly property int count: notifications.count
    property bool historyLoaded: false
    property int nextId: 1
    property var liveIds: new Map()

    function loadHistory(): void {
        if (historyLoaded)
            return;

        historyLoaded = true;
        const contents = history.text();
        if (!contents)
            return;

        try {
            const saved = JSON.parse(contents);
            if (!Array.isArray(saved))
                return;

            for (const entry of saved.slice(0, 50)) {
                if (!entry || typeof entry.summary !== "string")
                    continue;

                notifications.append({
                    notificationId: nextId++,
                    serverId: entry.serverId ?? 0,
                    appName: entry.appName ?? "Aplicación",
                    desktopEntry: entry.desktopEntry ?? "",
                    bluetoothIconName: entry.bluetoothIconName ?? "",
                    bluetoothDeviceName: entry.bluetoothDeviceName ?? "",
                    summary: entry.summary,
                    body: entry.body ?? "",
                    timestamp: entry.timestamp ?? 0,
                    actionLabels: "[]"
                });
            }
        } catch (error) {
            console.warn("Could not load notification history:", error);
        }
    }

    function saveHistory(): void {
        const saved = [];
        for (let index = 0; index < count; index++) {
            const entry = notifications.get(index);
            saved.push({
                notificationId: entry.notificationId,
                serverId: entry.serverId,
                appName: entry.appName,
                desktopEntry: entry.desktopEntry,
                bluetoothIconName: entry.bluetoothIconName,
                bluetoothDeviceName: entry.bluetoothDeviceName,
                summary: entry.summary,
                body: entry.body,
                timestamp: entry.timestamp
            });
        }
        history.setText(JSON.stringify(saved));
    }

    function indexForId(notificationId: int): int {
        for (let index = 0; index < count; index++) {
            if (notifications.get(index).notificationId === notificationId)
                return index;
        }
        return -1;
    }

    function receive(notification: Notification): void {
        loadHistory();
        notification.tracked = true;

        if (notification.lastGeneration) {
            for (let index = 0; index < count; index++) {
                const entry = notifications.get(index);
                if (entry.serverId === notification.id) {
                    liveIds.set(notification.id, entry.notificationId);
                    update(notification);
                    return;
                }
            }
        }

        const notificationId = nextId++;
        liveIds.set(notification.id, notificationId);
        const entry = snapshot(notification, notificationId, Date.now());
        notifications.insert(0, entry);
        while (count > 50)
            dismiss(notifications.get(count - 1).notificationId);
        saveHistory();

        if (!notification.lastGeneration)
            received(encodeURIComponent(JSON.stringify(entry)));
    }

    function snapshot(notification: Notification, notificationId: int, timestamp: real): var {
        const iconName = notification.hints["x-dis-bluetooth-icon"];
        const deviceName = notification.hints["x-dis-bluetooth-device"];
        return {
            notificationId: notificationId,
            serverId: notification.id,
            appName: notification.appName || "Aplicación",
            desktopEntry: notification.desktopEntry || "",
            bluetoothIconName: typeof iconName === "string" ? iconName : "",
            bluetoothDeviceName: typeof deviceName === "string" ? deviceName : "",
            summary: notification.summary || "Notificación",
            body: notification.body || "",
            timestamp: timestamp,
            actionLabels: JSON.stringify(notification.actions.map(action => action.text))
        };
    }

    function update(notification: Notification): void {
        const notificationId = liveIds.get(notification.id);
        const index = indexForId(notificationId ?? -1);
        if (index < 0)
            return;

        notifications.set(index, snapshot(notification, notificationId,
            notifications.get(index).timestamp));
    }

    function remove(notificationId: int): void {
        const index = indexForId(notificationId);
        if (index < 0)
            return;

        notifications.remove(index);
        removed(notificationId);
    }

    function liveNotification(notificationId: int): var {
        return server.trackedNotifications.values.find(
            notification => liveIds.get(notification.id) === notificationId);
    }

    function dismiss(notificationId: int): void {
        const notification = liveNotification(notificationId);
        remove(notificationId);
        notification?.dismiss();
        saveHistory();
    }

    function clearAll(): void {
        const live = Array.from(server.trackedNotifications.values);
        notifications.clear();
        live.forEach(notification => notification.dismiss());
        saveHistory();
    }

    function invokeAction(notificationId: int, index: int): void {
        const notification = liveNotification(notificationId);
        notification?.actions[index]?.invoke();
    }

    Component.onCompleted: loadHistory()

    FileView {
        id: history

        // This is also the path used by the former SwayNC integration.
        path: `${Quickshell.env("HOME")}/.local/state/dis/notifications.json`
        blockLoading: true
        atomicWrites: true
        printErrors: false
    }

    ListModel {
        id: notifications
    }

    NotificationServer {
        id: server

        actionsSupported: true
        persistenceSupported: true
        extraHints: ["x-dis-bluetooth-device", "x-dis-bluetooth-icon"]
        onNotification: notification => root.receive(notification)
    }

    Instantiator {
        model: server.trackedNotifications

        delegate: Connections {
            required property Notification modelData

            target: modelData

            function refresh(): void {
                if (target) {
                    root.update(target);
                    root.saveHistory();
                }
            }

            function onSummaryChanged(): void { Qt.callLater(refresh); }
            function onBodyChanged(): void { Qt.callLater(refresh); }
            function onAppNameChanged(): void { Qt.callLater(refresh); }
            function onDesktopEntryChanged(): void { Qt.callLater(refresh); }
            function onHintsChanged(): void { Qt.callLater(refresh); }
            function onActionsChanged(): void { Qt.callLater(refresh); }

            function onClosed(reason): void {
                const notificationId = root.liveIds.get(target.id);
                root.liveIds.delete(target.id);
                if (notificationId !== undefined) {
                    root.remove(notificationId);
                    root.saveHistory();
                }
            }
        }
    }
}
