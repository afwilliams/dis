import QtQuick
import Quickshell
import Quickshell.Hyprland

PanelWindow {
    id: root

    readonly property int topMargin: 8
    readonly property int reservedHeight: 38
    readonly property int shadowMargin: 12
    readonly property int animationHeight: 360
    property Component islandComponent
    property real startupProgress: 1

    signal dismissRequested()

    anchors {
        top: true
        left: true
        right: true
    }

    // Reserve room for the panels without resizing the Wayland surface mid-animation.
    implicitHeight: Math.max(animationHeight,
        island.item?.surfaceHeight ?? island.implicitHeight) + topMargin + shadowMargin
    color: "transparent"
    aboveWindows: true
    exclusiveZone: reservedHeight
    focusable: island.item
        ? island.item.requestsKeyboardFocus
        : false

    Shortcut {
        sequence: "Escape"
        enabled: root.focusable
        onActivated: {
            if (!island.item?.handleEscape?.())
                root.dismissRequested();
        }
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.focusable

        onCleared: {
            if (root.focusable && !island.item?.dismissPending?.())
                root.dismissRequested();
        }
    }

    mask: Region {
        item: island
        radius: island.item ? island.item.radius : 0
    }

    Loader {
        id: island

        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
        topMargin: root.topMargin - (1 - root.startupProgress)
            * (root.topMargin + island.height + root.shadowMargin)
        }

        width: implicitWidth
        height: implicitHeight
        opacity: Math.max(0, Math.min(1, root.startupProgress))
        scale: 0.92 + root.startupProgress * 0.08
        sourceComponent: root.islandComponent
    }
}
