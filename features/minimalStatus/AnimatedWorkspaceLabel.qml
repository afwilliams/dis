import QtQuick

Item {
    id: root

    required property string label

    property bool initialized: false
    property string displayedLabel: ""
    property int direction: 1

    implicitWidth: Math.max(
        16,
        incomingLabel.implicitWidth,
        outgoingLabel.implicitWidth
    )
    implicitHeight: 18
    clip: true

    function showLabel(nextLabel: string): void {
        if (!initialized)
            return;

        const previousNumber = Number(displayedLabel);
        const nextNumber = Number(nextLabel);
        const numericChange = !isNaN(previousNumber)
            && !isNaN(nextNumber)
            && previousNumber !== nextNumber;

        direction = numericChange && nextNumber < previousNumber ? -1 : 1;

        transition.stop();

        outgoingLabel.text = incomingLabel.text;
        outgoingLabel.y = 0;
        outgoingLabel.opacity = 1;

        incomingLabel.text = nextLabel;
        incomingLabel.y = direction * 6;
        incomingLabel.opacity = 0;

        displayedLabel = nextLabel;
        transition.restart();
    }

    onLabelChanged: showLabel(label)

    Component.onCompleted: {
        displayedLabel = label;
        incomingLabel.text = label;
        incomingLabel.y = 0;
        incomingLabel.opacity = 1;
        initialized = true;
    }

    Text {
        id: outgoingLabel

        width: parent.width
        height: parent.height
        color: "#f5f5f5"
        font.pixelSize: 12
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        opacity: 0
    }

    Text {
        id: incomingLabel

        width: parent.width
        height: parent.height
        color: "#f5f5f5"
        font.pixelSize: 12
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    ParallelAnimation {
        id: transition

        NumberAnimation {
            target: outgoingLabel
            property: "y"
            to: -root.direction * 6
            duration: 180
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: outgoingLabel
            property: "opacity"
            to: 0
            duration: 120
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: incomingLabel
            property: "y"
            to: 0
            duration: 180
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: incomingLabel
            property: "opacity"
            to: 1
            duration: 160
            easing.type: Easing.OutCubic
        }
    }
}
