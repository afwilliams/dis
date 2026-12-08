import QtQuick
import qs.ui.island

LevelFeedbackIsland {
    required property int volumePercent
    required property bool muted

    iconPath: "M3 9 H6 L11 5 V19 L6 15 H3 Z"
        + (muted ? " M15 9 L21 15 M21 9 L15 15"
            : volumePercent > 0 ? " M15 9 A4 4 0 0 1 15 15 M18 6 A8 8 0 0 1 18 18" : "")
    fillPercent: muted ? 0 : volumePercent
    label: muted ? "Silenciado" : `${volumePercent} %`
    dimmed: muted
}
