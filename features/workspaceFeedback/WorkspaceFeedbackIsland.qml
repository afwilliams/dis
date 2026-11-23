import QtQuick
import qs.features.workspaceContext
import qs.ui.island

IslandSurface {
    id: root

    required property var screen
    required property int revision

    property real feedbackWidth: 0

    implicitWidth: Math.max(320, feedbackWidth + 56)
    implicitHeight: 64
    contentPadding: 14

    onRevisionChanged: pulse.restart()

    WorkspaceContextState {
        id: contextState

        screen: root.screen
    }

    contentComponent: Item {
        Binding {
            target: root
            property: "feedbackWidth"
            value: feedbackView.implicitWidth
        }

        WorkspaceFeedbackView {
            id: feedbackView

            anchors.centerIn: parent
            width: implicitWidth
            height: implicitHeight
            label: contextState.label
            appIds: contextState.appIds
        }
    }

    Rectangle {
        id: outline

        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border.width: 1
        border.color: "#f5f5f5"
        opacity: 0.3
        z: 2
    }

    SequentialAnimation {
        id: pulse

        running: true

        NumberAnimation {
            target: outline
            property: "opacity"
            from: 0.25
            to: 0.9
            duration: 320
            easing.type: Easing.InOutSine
        }

        NumberAnimation {
            target: outline
            property: "opacity"
            from: 0.9
            to: 0.3
            duration: 420
            easing.type: Easing.InOutSine
        }
    }
}
