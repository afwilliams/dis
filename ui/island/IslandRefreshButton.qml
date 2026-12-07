import QtQuick
import QtQuick.Controls

AbstractButton {
    id: root

    implicitWidth: 24
    padding: 0
    hoverEnabled: true

    contentItem: Text {
        text: "↻"
        color: !root.enabled ? "#545454"
            : root.hovered ? "#8fbdff" : "#b8b8b8"
        font.pixelSize: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    ToolTip.visible: hovered
    ToolTip.delay: 450
    ToolTip.text: root.text
}
