import QtQuick
import "../theme"

// Sets the plain timer, and shows how it is going.
ButtonTile {
    readonly property var timer: app.plainTimer

    glyph: timer.paused ? "pause" : "timer"
    title: i18n("Timer")
    subtitle: timer.over ? timer.title : timer.active ? timer.leftText : i18n("Set one")
    detail: timer.active ? timer.detail : i18n("Click to set it")
    progress: timer.active && !timer.over ? timer.progress : -1
    accent: timer.over || timer.paused ? Theme.sand : Theme.sea
    active: timer.active
    actions: timer.active ? [
        {
            "glyph": "close",
            "text": i18n("Stop the timer"),
            "enabled": enabled,
            "run": () => timer.stop()
        }
    ] : []
    onTriggered: {
        if (timer.over)
            timer.stop();
        else if (timer.active)
            timer.togglePause();
        else
            app.setTimer();
    }
}
