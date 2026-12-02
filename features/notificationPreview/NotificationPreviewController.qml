import QtQuick
import Quickshell

Scope {
    id: root

    property bool blocked: false
    property bool notificationCenterOpen: false
    property bool doNotDisturb: false
    property bool vibrateOnly: false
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
        if (doNotDisturb || vibrateOnly || notificationCenterOpen)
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

    function openList(): void {
        pendingPayload = "";
        close();
        listRequested();
    }

    onBlockedChanged: {
        if (blocked && active) {
            pendingPayload = currentPayload;
            close();
        } else if (!blocked && pendingPayload.length > 0
                && !notificationCenterOpen
                && !doNotDisturb) {
            const payload = pendingPayload;
            pendingPayload = "";
            show(payload);
        }
    }

    onNotificationCenterOpenChanged: {
        if (notificationCenterOpen) {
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

    onVibrateOnlyChanged: {
        if (vibrateOnly) {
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
