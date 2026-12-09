import QtQuick
import qs.features.mediaPlayback

Item {
    id: root

    required property MediaPlaybackController controller

    signal clicked()

    implicitWidth: visualizer.implicitWidth
    implicitHeight: visualizer.implicitHeight
    visible: controller.isPlaying

    MediaPlaybackVisualizer {
        id: visualizer
        anchors.centerIn: parent
        controller: root.controller
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
