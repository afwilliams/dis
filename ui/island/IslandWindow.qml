import QtQuick
import Quickshell

PanelWindow {
    id: root

    readonly property int topMargin: 8
    readonly property int reservedHeight: 42
    readonly property int shadowMargin: 12
    property Component islandComponent

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: island.implicitHeight + topMargin + shadowMargin
    color: "transparent"
    aboveWindows: true
    exclusiveZone: reservedHeight
    focusable: false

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
