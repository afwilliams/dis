import QtQuick
import Quickshell

Scope {
    id: root

    property bool blocked: false
    property bool panelOpen: false
    property bool doNotDisturb: false
    property bool active: false
    property var notification: ({})
    property string currentPayload: ""
    property string pendingPayload: ""

    signal listRequested()

    function decode(payload: string): var {
        try {
            return JSON.parse(decodeURIComponent(payload));
        } catch (error) {
            console.warn("Could not decode notification preview:", error);
            return null;
        }
    }

    function show(payload: string): void {
        const decoded = decode(payload);

        if (!decoded)
            return;

        currentPayload = payload;
        notification = decoded;
        active = true;
        hideTimer.restart();
    }

    function request(payload: string): void {
        if (doNotDisturb || panelOpen)
            return;

        if (blocked) {
            pendingPayload = payload;
            return;
        }

        pendingPayload = "";
        show(payload);
    }

    function close(): void {
        hideTimer.stop();
        active = false;
        currentPayload = "";
    }

    function dismiss(): void {
        pendingPayload = "";
        close();
    }

    function remove(notificationId: int): void {
        if (pendingPayload && decode(pendingPayload)?.notificationId === notificationId)
            pendingPayload = "";
        if (active && notification.notificationId === notificationId)
            close();
    }

    function openList(): void {
        dismiss();
        listRequested();
    }

    onBlockedChanged: {
        if (blocked && active) {
            pendingPayload = currentPayload;
            close();
        } else if (!blocked && pendingPayload.length > 0
                && !panelOpen
                && !doNotDisturb) {
            const payload = pendingPayload;
            pendingPayload = "";
            show(payload);
        }
    }

    onPanelOpenChanged: {
        if (panelOpen) {
            pendingPayload = "";
            close();
        }
    }

    onDoNotDisturbChanged: {
        if (doNotDisturb) {
            pendingPayload = "";
            close();
        }
    }

    Timer {
        id: hideTimer

        interval: 4000
        onTriggered: root.close()
    }
}
