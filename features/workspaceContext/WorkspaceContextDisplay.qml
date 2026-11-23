import QtQuick

Item {
    id: root

    required property var screen

    property alias showApps: view.showApps
    property alias capsuleHeight: view.capsuleHeight
    property alias horizontalPadding: view.horizontalPadding
    property alias labelFontSize: view.labelFontSize
    property alias dividerHeight: view.dividerHeight
    property alias iconSize: view.iconSize
    property alias iconSpacing: view.iconSpacing

    readonly property int appCount: view.appCount

    implicitWidth: view.implicitWidth
    implicitHeight: view.implicitHeight

    WorkspaceContextState {
        id: state

        screen: root.screen
    }

    WorkspaceContextView {
        id: view

        anchors.fill: parent
        label: state.label
        appIds: state.appIds
    }
}
