import QtQuick
import Quickshell

Scope {
    id: root

    property bool panelOpen: false
    property bool doNotDisturb: false
    property bool active: false
    property var notification: ({})

    signal listRequested()

    function decode(payload: string): var {
        try {
            return JSON.parse(decodeURIComponent(payload));
        } catch (error) {
            console.warn("Could not decode notification preview:", error);
            return null;
        }
    }

    function request(payload: string): void {
        if (doNotDisturb || panelOpen)
            return;

        const decoded = decode(payload);

        if (!decoded)
            return;

        notification = decoded;
        active = true;
        hideTimer.restart();
    }

    function close(): void {
        hideTimer.stop();
        active = false;
    }

    function remove(notificationId: int): void {
        if (active && notification.notificationId === notificationId)
            close();
    }

    function openList(): void {
        close();
        listRequested();
    }

    onPanelOpenChanged: {
        if (panelOpen)
            close();
    }

    onDoNotDisturbChanged: {
        if (doNotDisturb)
            close();
    }

    Timer {
        id: hideTimer

        interval: 4000
        onTriggered: root.close()
    }
}
