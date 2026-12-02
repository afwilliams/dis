import QtQuick

Item {
    id: root

    required property Component targetComponent

    readonly property alias item: loader.item
    readonly property real radius: loader.item ? loader.item.radius : 0
    readonly property bool requestsKeyboardFocus: loader.item
        ? loader.item.requestsKeyboardFocus
        : false

    property Component displayedComponent
    property real contentOpacity: 1
    property bool initialized: false
    property bool dimensionsFrozen: false
    property real frozenWidth: 0
    property real frozenHeight: 0

    implicitWidth: dimensionsFrozen
        ? frozenWidth
        : loader.item ? loader.item.implicitWidth : 0
    implicitHeight: dimensionsFrozen
        ? frozenHeight
        : loader.item ? loader.item.implicitHeight : 0

    onTargetComponentChanged: {
        if (initialized) {
            frozenWidth = width;
            frozenHeight = height;
            dimensionsFrozen = true;
            transition.restart();
        } else {
            displayedComponent = targetComponent;
        }
    }

    Component.onCompleted: {
        displayedComponent = targetComponent;
    }

    function releaseDimensions(): void {
        if (loader.item && displayedComponent === targetComponent)
            dimensionsFrozen = false;
    }

    Behavior on implicitWidth {
        enabled: root.initialized

        NumberAnimation {
            duration: 250
            easing.type: Easing.OutCubic
        }
    }

    Behavior on implicitHeight {
        enabled: root.initialized

        NumberAnimation {
            duration: 250
            easing.type: Easing.OutCubic
        }
    }

    Binding {
        target: loader.item
        property: "contentOpacity"
        value: root.contentOpacity
        when: loader.item !== null
    }

    Loader {
        id: loader

        anchors.fill: parent
        sourceComponent: root.displayedComponent

        onLoaded: {
            if (!root.initialized) {
                root.initialized = true;
            } else if (root.dimensionsFrozen) {
                Qt.callLater(root.releaseDimensions);
            }
        }
    }

    SequentialAnimation {
        id: transition

        NumberAnimation {
            target: root
            property: "contentOpacity"
            to: 0
            duration: 90
            easing.type: Easing.InOutQuad
        }

        ScriptAction {
            script: root.displayedComponent = root.targetComponent
        }

        PauseAnimation {
            duration: 70
        }

        NumberAnimation {
            target: root
            property: "contentOpacity"
            to: 1
            duration: 180
            easing.type: Easing.InOutQuad
        }
    }
}
