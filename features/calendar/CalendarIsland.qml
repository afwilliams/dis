import QtQuick
import QtQuick.Controls
import Quickshell
import qs.ui.island

IslandSurface {
    id: root

    required property bool active

    readonly property var calendarLocale: Qt.locale("es_ES")
    property int monthOffset: 0
    readonly property date displayedMonth: new Date(
        clock.date.getFullYear(), clock.date.getMonth() + monthOffset, 1)

    implicitWidth: 278
    implicitHeight: 2 * contentPadding + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    onActiveChanged: if (active) monthOffset = 0

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    contentComponent: Column {
        spacing: 6
        enabled: root.active

        Item {
            width: parent.width
            height: 30

            Text {
                anchors {
                    left: parent.left
                    right: todayButton.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }

                text: clock.date.toLocaleDateString(root.calendarLocale, "dddd d 'de' MMMM")
                color: "#f5f5f5"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            IslandActionButton {
                id: todayButton

                anchors.right: parent.right
                text: "Hoy"
                enabled: root.monthOffset !== 0
                onClicked: root.monthOffset = 0
            }
        }

        Item {
            width: parent.width
            height: 30

            IslandActionButton {
                anchors.left: parent.left
                width: 30
                text: "‹"
                Accessible.name: "Mes anterior"
                onClicked: root.monthOffset--
            }

            Text {
                anchors.centerIn: parent
                text: monthGrid.title
                color: "#f5f5f5"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            IslandActionButton {
                anchors.right: parent.right
                width: 30
                text: "›"
                Accessible.name: "Mes siguiente"
                onClicked: root.monthOffset++
            }
        }

        DayOfWeekRow {
            width: parent.width
            height: 20
            padding: 0
            spacing: 0
            locale: root.calendarLocale

            delegate: Text {
                required property string shortName

                text: shortName
                color: "#a8a8a8"
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        MonthGrid {
            id: monthGrid

            width: parent.width
            height: 162
            padding: 0
            spacing: 0
            locale: root.calendarLocale
            month: root.displayedMonth.getMonth()
            year: root.displayedMonth.getFullYear()

            delegate: Item {
                required property var model

                readonly property bool inMonth: model.month === monthGrid.month
                readonly property bool isToday: inMonth
                    && model.day === clock.date.getDate()
                    && model.month === clock.date.getMonth()
                    && model.year === clock.date.getFullYear()

                Rectangle {
                    anchors.centerIn: parent
                    visible: parent.isToday
                    width: 24
                    height: width
                    radius: height / 2
                    color: "#294363"
                }

                Text {
                    anchors.centerIn: parent
                    text: model.day
                    color: parent.inMonth ? "#f5f5f5" : "#666666"
                    font.pixelSize: 12
                    font.weight: parent.isToday ? Font.DemiBold : Font.Normal
                }
            }
        }
    }
}
