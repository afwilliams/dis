import QtQuick
import QtQuick.Controls
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import qs.ui.island

IslandSurface {
    id: root

    required property bool active

    signal closeRequested()

    implicitWidth: 360
    implicitHeight: 2 * contentPadding + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    function launch(entry: DesktopEntry): void {
        if (!active || !entry)
            return;

        // Quickshell's execute() does not honor Terminal=true.
        if (entry.runInTerminal || entry.command.length === 0)
            Quickshell.execDetached(["gtk-launch", entry.id]);
        else
            entry.execute();

        closeRequested();
    }

    contentComponent: Column {
        spacing: 14
        enabled: root.active

        TextField {
            id: search

            width: parent.width
            implicitHeight: 34
            leftPadding: 32
            rightPadding: 12
            placeholderText: "Buscar aplicaciones…"
            placeholderTextColor: "#999999"
            color: "#f5f5f5"
            selectionColor: "#294363"
            font.pixelSize: 13
            focus: true

            Component.onCompleted: if (root.active) forceActiveFocus()
            Keys.onDownPressed: results.moveSelection(1)
            Keys.onUpPressed: results.moveSelection(-1)
            onAccepted: root.launch(matches.values[results.currentIndex] ?? null)

            background: Rectangle {
                radius: height / 2
                color: "#1c1c1c"
            }

            Shape {
                anchors {
                    left: parent.left
                    leftMargin: 10
                    verticalCenter: parent.verticalCenter
                }

                width: 14
                height: 14

                ShapePath {
                    strokeColor: "#999999"
                    strokeWidth: 1.4
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap

                    PathSvg {
                        path: "M10 6 A4 4 0 1 0 2 6 A4 4 0 1 0 10 6 Z M9 9 L12 12"
                    }
                }
            }
        }

        ListView {
            id: results

            readonly property int visibleRows: 7
            readonly property int rowHeight: 42
            readonly property int filterTransitionDuration: 220

            width: parent.width
            height: Math.min(count, visibleRows) * rowHeight
            visible: height > 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel {
                id: matches

                comparisonMode: ObjectComparison.Identity
                values: {
                    const terms = search.text.trim().toLowerCase().split(/\s+/);
                    return Array.from(DesktopEntries.applications.values)
                        .filter(entry => {
                            if (entry.noDisplay)
                                return false;

                            const name = `${entry.name} ${entry.genericName}`.toLowerCase();
                            return terms.every(term => name.includes(term));
                        })
                        .sort((left, right) => left.name.localeCompare(right.name));
                }

                onValuesChanged: {
                    results.currentIndex = values.length > 0 ? 0 : -1;
                    results.positionViewAtBeginning();
                }
            }

            Behavior on height {
                id: viewportResize

                SequentialAnimation {
                    PauseAnimation {
                        duration: viewportResize.targetValue < results.height
                            ? results.filterTransitionDuration : 0
                    }

                    PropertyAction {}
                }
            }

            remove: Transition {
                NumberAnimation {
                    property: "opacity"
                    to: 0
                    duration: results.filterTransitionDuration
                    easing.type: Easing.InCubic
                }

                NumberAnimation {
                    property: "scale"
                    to: 0.85
                    duration: results.filterTransitionDuration
                    easing.type: Easing.OutCubic
                }
            }

            displaced: Transition {
                NumberAnimation {
                    property: "y"
                    duration: results.filterTransitionDuration
                    easing.type: Easing.OutCubic
                }
            }

            function moveSelection(offset: int): void {
                if (count > 0)
                    currentIndex = (currentIndex + offset + count) % count;
            }

            delegate: Rectangle {
                required property DesktopEntry modelData
                required property int index

                width: results.width
                height: results.rowHeight
                enabled: index >= 0
                z: index >= 0 ? 1 : 0
                radius: height / 2
                color: ListView.isCurrentItem ? "#383838"
                    : pointer.hovered ? "#252525" : "transparent"

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    IconImage {
                        id: appIcon

                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        height: 20
                        source: modelData.icon.startsWith("/") ? `file://${modelData.icon}`
                            : Quickshell.iconPath(modelData.icon || "application-x-executable", true)
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - appIcon.width - parent.spacing
                        spacing: 2

                        Text {
                            width: parent.width
                            text: modelData.name
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: "#f5f5f5"
                            font.pixelSize: 12
                        }

                        Text {
                            width: parent.width
                            text: modelData.comment.trim() || modelData.genericName.trim()
                            visible: text.length > 0 && text !== modelData.name
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: "#a8a8a8"
                            font.pixelSize: 10
                        }
                    }
                }

                HoverHandler {
                    id: pointer

                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: root.launch(modelData)
                }
            }
        }

        Text {
            width: parent.width
            height: 28
            visible: results.count === 0 && results.height === 0
            text: "No hay aplicaciones que coincidan."
            color: "#a8a8a8"
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
    }
}
