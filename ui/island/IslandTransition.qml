import QtQuick

Item {
    id: root

    required property Component targetComponent
    required property Component compactComponent

    signal pendingDismissRequested()

    readonly property alias item: loader.item
    readonly property real radius: loader.item ? loader.item.radius : 0
    readonly property bool displayedPanel: loader.item?.requestsKeyboardFocus ?? false
    readonly property bool requestsKeyboardFocus: displayedPanel
        || (returningToCompact && targetComponent !== compactComponent && retainPanelFocus)

    function handleEscape(): bool {
        return dismissPending() || (loader.item?.handleEscape?.() ?? false);
    }

    function dismissPending(): bool {
        if (!returningToCompact || targetComponent === compactComponent)
            return false;

        pendingDismissRequested();
        return true;
    }

    property Component displayedComponent
    property Component stepComponent
    property bool returningToCompact: false
    property bool retainPanelFocus: false
    property real contentOpacity: 1
    property real contentScale: 1
    property bool initialized: false
    property bool dimensionsFrozen: false
    property real frozenWidth: 0
    property real frozenHeight: 0

    readonly property real targetHeight: loader.item?.implicitHeight ?? 0
    readonly property real surfaceHeight: dimensionsFrozen
        ? frozenHeight
        : Math.max(implicitHeight, targetHeight)

    readonly property real panelReveal: {
        if (!transition.running || dimensionsFrozen || !displayedPanel)
            return 1;

        const widthRatio = width / Math.max(1, loader.item.implicitWidth);
        const heightRatio = height / Math.max(1, loader.item.implicitHeight);
        const fit = Math.min(widthRatio, heightRatio);
        return Math.max(0, Math.min(1, (fit - 0.85) / 0.12));
    }

    implicitWidth: dimensionsFrozen
        ? frozenWidth
        : loader.item ? loader.item.implicitWidth : 0
    implicitHeight: dimensionsFrozen
        ? frozenHeight
        : targetHeight

    function updateTransition(): void {
        if (!initialized) {
            displayedComponent = targetComponent;
            return;
        }

        if (returningToCompact)
            return;

        if (displayedComponent !== compactComponent && displayedComponent !== targetComponent) {
            retainPanelFocus = displayedPanel;
            returningToCompact = true;
            startStep(compactComponent);
        } else {
            startStep(targetComponent);
        }
    }

    function startStep(component: Component): void {
        const displayedOpacity = contentOpacity * panelReveal;
        transition.stop();
        contentOpacity = displayedOpacity;
        frozenWidth = width;
        frozenHeight = height;
        dimensionsFrozen = true;
        stepComponent = component;
        transition.start();
    }

    onTargetComponentChanged: updateTransition()

    Component.onCompleted: {
        displayedComponent = targetComponent;
    }

    function releaseDimensions(): void {
        if (loader.item && displayedComponent === stepComponent)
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
        value: root.contentOpacity * root.panelReveal
        when: loader.item !== null
    }

    Loader {
        id: loader

        anchors.fill: parent
        sourceComponent: root.displayedComponent
        scale: root.contentScale

        onLoaded: {
            if (!root.initialized)
                root.initialized = true;
        }
    }

    SequentialAnimation {
        id: transition

        onFinished: {
            root.returningToCompact = false;
            root.retainPanelFocus = false;

            if (root.displayedComponent !== root.targetComponent)
                root.updateTransition();
        }

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "contentOpacity"
                to: 0
                duration: 85
                easing.type: Easing.InOutQuad
            }

            NumberAnimation {
                target: root
                property: "contentScale"
                to: 0.95
                duration: 85
                easing.type: Easing.InCubic
            }
        }

        ScriptAction {
            script: {
                root.displayedComponent = root.stepComponent;
                root.contentScale = 0.92;
                Qt.callLater(root.releaseDimensions);
            }
        }

        PauseAnimation {
            duration: 35
        }

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "contentOpacity"
                to: 1
                duration: 190
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: root
                property: "contentScale"
                from: 0.92
                to: 1
                duration: 320
                easing.type: Easing.OutBack
                easing.overshoot: 1.55
            }
        }
    }
}
