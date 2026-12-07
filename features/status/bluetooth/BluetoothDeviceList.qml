import QtQuick
import QtQuick.Controls

ListView {
    id: root

    required property bool active

    readonly property int rowHeight: 64
    readonly property int maxVisibleRows: 3
    readonly property int capacityHeight: maxVisibleRows * (rowHeight + spacing) - spacing
    readonly property bool scrollable: count > maxVisibleRows

    implicitHeight: Math.max(0, Math.min(count, maxVisibleRows) * (rowHeight + spacing) - spacing)
    spacing: 4
    clip: true
    interactive: active && scrollable
    boundsBehavior: Flickable.StopAtBounds

    ScrollBar.vertical: ScrollBar {
        width: 4
        padding: 0
        policy: root.scrollable ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff

        contentItem: Rectangle {
            radius: 2
            color: "#7194c7"
        }
    }
}
