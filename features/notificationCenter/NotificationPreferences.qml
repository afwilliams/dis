import Quickshell
import Quickshell.Io

Scope {
    property alias vibrateOnly: preferences.vibrateOnly

    FileView {
        id: preferenceFile

        path: Quickshell.statePath("notification-preferences.json")
        blockLoading: true
        atomicWrites: true
        printErrors: false

        onAdapterUpdated: writeAdapter()
        onLoadFailed: writeAdapter()

        JsonAdapter {
            id: preferences

            property bool vibrateOnly: false
        }
    }
}
