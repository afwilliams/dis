import QtQml
import Quickshell.Hyprland

QtObject {
    required property var screen

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property var workspace: monitor ? monitor.activeWorkspace : null
    readonly property string label: workspace
        ? workspace.id > 0 ? workspace.id.toString() : workspace.name
        : "—"
    readonly property var appIds: uniqueAppIds(
        workspace ? workspace.toplevels.values : []
    )

    function uniqueAppIds(toplevels): list<string> {
        const appIds = [];
        const seen = {};

        for (const toplevel of toplevels) {
            const waylandAppId = toplevel.wayland
                ? toplevel.wayland.appId
                : "";
            const ipcAppId = toplevel.lastIpcObject
                ? toplevel.lastIpcObject.class
                : "";
            const appId = (waylandAppId || ipcAppId || "").trim();
            const key = appId.toLowerCase();

            if (appId.length === 0 || seen[key])
                continue;

            seen[key] = true;
            appIds.push(appId);
        }

        return appIds;
    }
}
