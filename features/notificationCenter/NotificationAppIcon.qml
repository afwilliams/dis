import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.features.status.bluetooth

Item {
    id: root

    required property string appName
    required property string desktopEntry
    property string bluetoothIconName: ""
    property string bluetoothDeviceName: ""

    readonly property bool hasBluetoothIcon: bluetoothIconName.length > 0
    readonly property string lookupId: desktopEntry.length > 0
        ? desktopEntry
        : appName
    readonly property int desktopEntryCount: DesktopEntries.applications.values.length
    readonly property var entry: {
        const count = desktopEntryCount;
        return DesktopEntries.heuristicLookup(lookupId);
    }
    readonly property string iconSource: {
        if (!entry || !entry.icon)
            return "";

        return entry.icon.startsWith("/")
            ? `file://${entry.icon}`
            : Quickshell.iconPath(entry.icon, true);
    }
    readonly property string fallbackLabel: appName.length > 0
        ? appName.charAt(0).toUpperCase()
        : "N"

    implicitWidth: 32
    implicitHeight: 32

    Rectangle {
        anchors.fill: parent
        radius: 9
        color: "#22324a"
        visible: root.hasBluetoothIcon || root.iconSource.length === 0

        Text {
            anchors.centerIn: parent
            visible: !root.hasBluetoothIcon
            text: root.fallbackLabel
            color: "#8fbdff"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        BluetoothDeviceIcon {
            anchors.centerIn: parent
            visible: root.hasBluetoothIcon
            iconName: root.bluetoothIconName
            deviceName: root.bluetoothDeviceName
        }
    }

    IconImage {
        anchors.fill: parent
        source: root.iconSource
        visible: !root.hasBluetoothIcon && root.iconSource.length > 0
        mipmap: true
    }
}
