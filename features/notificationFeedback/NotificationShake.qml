import QtQuick
import Quickshell.Hyprland

Item {
    id: root

    required property int revision
    required property var screen

    property bool initialized: false
    property real offset: 0

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property bool canTrigger: initialized && (monitor?.focused ?? false)

    onRevisionChanged: {
        if (revision > 0 && canTrigger)
            shake.restart();
    }

    Component.onCompleted: initialized = true

    SequentialAnimation {
        id: shake

        NumberAnimation {
            target: root
            property: "offset"
            from: 0
            to: 3
            duration: 45
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: root
            property: "offset"
            from: 3
            to: -3
            duration: 60
            easing.type: Easing.InOutCubic
        }

        NumberAnimation {
            target: root
            property: "offset"
            from: -3
            to: 2
            duration: 55
            easing.type: Easing.InOutCubic
        }

        NumberAnimation {
            target: root
            property: "offset"
            from: 2
            to: -2
            duration: 55
            easing.type: Easing.InOutCubic
        }

        NumberAnimation {
            target: root
            property: "offset"
            from: -2
            to: 1
            duration: 50
            easing.type: Easing.InOutCubic
        }

        NumberAnimation {
            target: root
            property: "offset"
            from: 1
            to: 0
            duration: 95
            easing.type: Easing.OutCubic
        }
    }

}
