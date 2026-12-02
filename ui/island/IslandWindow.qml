import QtQuick
import Quickshell
import Quickshell.Hyprland

PanelWindow {
    id: root

    readonly property int topMargin: 8
    readonly property int reservedHeight: 38
    readonly property int shadowMargin: 12
    property Component islandComponent

    signal dismissRequested()

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: island.implicitHeight + topMargin + shadowMargin
    color: "transparent"
    aboveWindows: true
    exclusiveZone: reservedHeight
    focusable: island.item
        ? island.item.requestsKeyboardFocus
        : false

    Shortcut {
        sequence: "Escape"
        enabled: root.focusable
        onActivated: root.dismissRequested()
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.focusable

        onCleared: {
            if (root.focusable)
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
            topMargin: root.topMargin
        }

        width: implicitWidth
        height: implicitHeight
        sourceComponent: root.islandComponent
    }
}
