import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    required property string appId

    property real iconSize: 16

    readonly property int desktopEntryCount: DesktopEntries.applications.values.length
    readonly property var desktopEntry: {
        const count = desktopEntryCount;
        return DesktopEntries.heuristicLookup(appId);
    }
    readonly property string iconSource: {
        if (!desktopEntry || !desktopEntry.icon)
            return "";

        return desktopEntry.icon.startsWith("/")
            ? `file://${desktopEntry.icon}`
            : Quickshell.iconPath(desktopEntry.icon, true);
    }
    readonly property string fallbackLabel: {
        const parts = appId.split(".");
        const name = parts.length > 0 ? parts[parts.length - 1] : appId;
        return name.length > 0 ? name.charAt(0).toUpperCase() : "?";
    }

    implicitWidth: iconSize
    implicitHeight: iconSize

    IconImage {
        anchors.fill: parent
        source: root.iconSource
        visible: root.iconSource.length > 0
        mipmap: true
    }

    Text {
        anchors.centerIn: parent
        visible: root.iconSource.length === 0
        text: root.fallbackLabel
        color: "#0a0a0a"
        font.pixelSize: Math.max(9, root.iconSize * 0.56)
        font.weight: Font.DemiBold
    }
}
