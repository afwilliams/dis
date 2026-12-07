import QtQuick
import QtQuick.Controls

Button {
    id: control

    implicitHeight: 30
    leftPadding: 10
    rightPadding: 10

    contentItem: Text {
        text: control.text
        color: control.enabled ? "#f5f5f5" : "#777777"
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: 7
        color: control.highlighted && control.enabled ? "#294363"
            : control.hovered || control.checked ? "#292929" : "#1c1c1c"
        border.color: control.visualFocus ? "#7194c7" : "transparent"
    }
}
