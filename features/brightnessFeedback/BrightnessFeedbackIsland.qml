import qs.ui.island

LevelFeedbackIsland {
    required property int brightnessPercent

    iconPath: "M16 12 A4 4 0 1 0 8 12 A4 4 0 1 0 16 12"
        + " M12 2 V5 M12 19 V22 M2 12 H5 M19 12 H22"
        + " M5 5 L7 7 M17 17 L19 19 M5 19 L7 17 M17 7 L19 5"
    fillPercent: brightnessPercent
    label: `${brightnessPercent} %`
}
