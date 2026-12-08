import QtQuick
import QtQuick.Controls
import Quickshell.Io
import qs.ui.island

IslandSurface {
    id: root

    required property bool active

    property var shortcuts: []
    property string errorMessage: ""
    readonly property int rowHeight: 30
    readonly property int visibleRows: 7

    implicitWidth: 360
    implicitHeight: 2 * contentPadding + (contentItem?.implicitHeight ?? 0)
    requestsKeyboardFocus: true

    function shortcutLabel(bind): string {
        const modifiers = [
            [64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"],
            [2, "Caps Lock"], [16, "Mod2"], [32, "Mod3"], [128, "Mod5"]
        ];
        const keys = modifiers.filter(modifier => bind.modmask & modifier[0])
            .map(modifier => modifier[1]);
        keys.push(bind.key || `Código ${bind.keycode}`);
        return keys.join(" + ");
    }

    function loadShortcuts(output: string): void {
        try {
            const binds = JSON.parse(output);
            const described = [];
            const undescribed = [];

            for (const bind of binds) {
                if (bind.mouse || bind.key?.startsWith("mouse:") || (!bind.key && !bind.keycode))
                    continue;

                const description = bind.description?.trim() || "";
                const shortcut = {
                    keys: shortcutLabel(bind),
                    description: description || "Sin descripción",
                    submap: bind.submap || "",
                    described: description.length > 0
                };
                (shortcut.described ? described : undescribed).push(shortcut);
            }

            shortcuts = described.concat(undescribed);
        } catch (error) {
            errorMessage = "No se pudo leer la lista de atajos de Hyprland.";
        }
    }

    onActiveChanged: {
        if (active) {
            shortcuts = [];
            errorMessage = "";
        }
    }

    Process {
        id: query

        command: ["hyprctl", "binds", "-j"]
        running: root.active
        stdout: StdioCollector { id: output }

        onExited: (exitCode, exitStatus) => {
            if (!root.active)
                return;

            if (exitCode === 0 && exitStatus === 0)
                root.loadShortcuts(output.text);
            else
                root.errorMessage = "No se pudo consultar Hyprland.";
        }
    }

    contentComponent: Column {
        spacing: 8

        Text {
            text: root.shortcuts.length > 0
                ? `Atajos de teclado · ${root.shortcuts.length}` : "Atajos de teclado"
            color: "#f5f5f5"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        ListView {
            id: shortcutList

            width: parent.width
            height: Math.min(count, root.visibleRows) * root.rowHeight
            visible: count > 0
            clip: true
            focus: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.shortcuts

            delegate: Rectangle {
                required property var modelData

                width: shortcutList.width - 8
                height: root.rowHeight
                color: ListView.isCurrentItem && shortcutList.activeFocus
                    ? "#222d3d" : "transparent"
                radius: 6

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    spacing: 8

                    Text {
                        width: 144
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.keys
                        color: "#8fbdff"
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }

                    Text {
                        width: parent.width - 144 - parent.spacing
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.submap
                            ? `${modelData.description} (${modelData.submap})` : modelData.description
                        color: modelData.described ? "#f5f5f5" : "#8c8c8c"
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {
                width: 4
                padding: 0
                policy: shortcutList.count > root.visibleRows
                    ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff

                contentItem: Rectangle {
                    radius: 2
                    color: "#7194c7"
                }
            }
        }

        Text {
            width: parent.width
            visible: root.shortcuts.length === 0
            text: root.errorMessage || (query.running
                ? "Cargando atajos…" : "No hay atajos de teclado.")
            color: "#a8a8a8"
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }
    }
}
