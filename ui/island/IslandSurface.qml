import QtQuick
import QtQuick.Effects

Rectangle {
    id: root

    property Component contentComponent
    readonly property alias contentItem: contentLoader.item
    property int contentPadding: 12
    property int contentHorizontalPadding: contentPadding
    property real contentOpacity: 1
    property real cornerRadius: 14
    property bool requestsKeyboardFocus: false

    implicitWidth: 250
    implicitHeight: 34
    color: "#0a0a0a"
    radius: cornerRadius

    layer.enabled: true
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: "#000000"
        shadowOpacity: 0.26
        shadowBlur: 0.55
        blurMax: 14
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
        shadowScale: 1.015
    }

    Item {
        anchors.fill: parent
        clip: root.requestsKeyboardFocus

        Loader {
            id: contentLoader

            anchors {
                top: parent.top
                bottom: parent.bottom
                horizontalCenter: parent.horizontalCenter
                topMargin: root.contentPadding
                bottomMargin: root.contentPadding
            }

            width: Math.max(0, Math.max(parent.width,
                root.requestsKeyboardFocus ? root.implicitWidth : 0)
                - 2 * root.contentHorizontalPadding)
            opacity: root.contentOpacity
            sourceComponent: root.contentComponent
        }
    }
}
