import QtQuick
import qs.ui.island

IslandSurface {
    implicitWidth: 380
    implicitHeight: 90
    contentPadding: 20

    contentComponent: Text {
        text: "Isla activada\nPulsa SUPER + I para volver"
        color: "#f5f5f5"
        font.pixelSize: 14
        font.weight: Font.Medium
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
