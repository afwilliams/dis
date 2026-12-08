import QtQuick
import QtQuick.Controls
import Quickshell.Services.Pipewire
import qs.features.volumeFeedback
import qs.ui.island

IslandSurface {
    id: root

    required property bool active
    required property VolumeFeedbackController volumeFeedback

    signal closeRequested()

    readonly property var outputSinks: {
        const sinks = [];
        for (const node of Pipewire.nodes.values) {
            if (node.isSink && !node.isStream && node.ready)
                sinks.push(node);
        }
        sinks.sort((left, right) =>
            (left.description || left.name).localeCompare(right.description || right.name));
        return sinks;
    }
    readonly property PwNode activeSink: Pipewire.defaultAudioSink

    implicitWidth: 360
    implicitHeight: contentPadding * 2 + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    function handleEscape(): bool {
        closeRequested();
        return true;
    }

    function selectOutput(node): void {
        if (!node || !node.isSink || node.isStream)
            return;

        Pipewire.preferredDefaultAudioSink = node;
    }

    contentComponent: Column {
        spacing: 6
        enabled: root.active

        Item {
            width: parent.width
            height: 20

            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }

                text: "Audio"
                color: "#f5f5f5"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                text: "×"
                color: closeArea.containsMouse ? "#f5f5f5" : "#777777"
                font.pixelSize: 16

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        Item {
            width: parent.width
            height: 38
            visible: root.volumeFeedback.audioState !== null

            Text {
                anchors {
                    left: parent.left
                    top: parent.top
                }

                text: root.volumeFeedback.muted ? "Silenciado" : "Volumen"
                color: "#b8b8b8"
                font.pixelSize: 11
            }

            Text {
                anchors {
                    right: parent.right
                    top: parent.top
                }

                text: root.volumeFeedback.muted
                    ? "—" : `${root.volumeFeedback.volumePercent} %`
                color: "#f5f5f5"
                font.pixelSize: 11
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }

                height: 5
                radius: 3
                color: "#303030"

                Rectangle {
                    width: root.volumeFeedback.muted ? 0
                        : parent.width * Math.min(root.volumeFeedback.volumePercent, 100) / 100
                    height: parent.height
                    radius: height / 2
                    color: "#8fbdff"
                }
            }
        }

        Item {
            width: parent.width
            height: 18

            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }

                text: "Selecciona una salida"
                color: "#b8b8b8"
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }

        ListView {
            id: outputList

            width: parent.width
            height: Math.min(count, 3) * 48
            visible: count > 0
            model: root.outputSinks
            clip: true
            spacing: 3
            focus: root.active
            keyNavigationEnabled: true
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: outputList.width - 8
                height: 45
                radius: 8
                color: modelData === root.activeSink
                    ? "#192330"
                    : hover.hovered || activeFocus ? "#252525" : "#171717"
                activeFocusOnTab: true

                Keys.onReturnPressed: root.selectOutput(modelData)
                Keys.onEnterPressed: root.selectOutput(modelData)

                HoverHandler {
                    id: hover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: root.selectOutput(modelData)
                }

                Text {
                    anchors {
                        left: parent.left
                        right: selectedMark.left
                        leftMargin: 10
                        rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }

                    text: modelData.description || modelData.name
                    color: "#f5f5f5"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }

                Text {
                    id: selectedMark

                    anchors {
                        right: parent.right
                        rightMargin: 10
                        verticalCenter: parent.verticalCenter
                    }

                    text: modelData === root.activeSink ? "✓" : ""
                    color: "#8fbdff"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }
            }

            ScrollBar.vertical: ScrollBar {
                width: 4
                padding: 0
                policy: outputList.count > 3
                    ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff

                contentItem: Rectangle {
                    radius: 2
                    color: "#7194c7"
                }
            }
        }

        Text {
            width: parent.width
            height: outputList.count === 0 ? 34 : 0
            visible: outputList.count === 0
            text: Pipewire.ready
                ? "No hay salidas de audio disponibles."
                : "Cargando dispositivos de audio…"
            color: "#a8a8a8"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
        }
    }
}
