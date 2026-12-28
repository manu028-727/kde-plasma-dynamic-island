import QtQuick
import "../theme"

// Starts the focus timer, and shows how it is going.
ButtonTile {
    readonly property var timer: app.focusTimer

    glyph: timer.paused ? "pause" : timer.kind === "break" && timer.active ? "cup" : timer.active && !timer.over ? "hands" : "timer"
    title: timer.active ? timer.title : i18n("Focus")
    subtitle: timer.over ? timer.detail : timer.active ? timer.leftText : i18np("%1 minute", "%1 minutes", timer.focusMinutes)
    detail: timer.active ? timer.over ? "" : timer.detail : i18n("Click to start")
    progress: timer.active && !timer.over ? timer.progress : -1
    accent: timer.over || timer.paused ? Theme.sand : timer.kind === "break" ? Theme.mint : Theme.sea
    active: timer.active
    actions: timer.active ? [
        {
            "glyph": "close",
            "text": i18n("Stop the timer"),
            "enabled": enabled,
            "run": () => timer.stop()
        }
    ] : [
        {
            "glyph": "cup",
            "text": i18n("Start a break"),
            "enabled": enabled,
            "run": () => timer.start("break")
        }
    ]
    onTriggered: {
        if (timer.over)
            timer.start(timer.kind === "break" ? "focus" : "break");
        else if (timer.active)
            timer.togglePause();
        else
            timer.start("focus");
    }
}
