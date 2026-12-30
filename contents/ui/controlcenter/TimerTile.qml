import QtQuick
import "../theme"

// Sets the plain timer, and shows how it is going.
ButtonTile {
    readonly property var timer: app.plainTimer
    // How many times fit next to each other without being cut off.
    readonly property int places: Math.floor((width - 2 * Theme.tilePadding + Theme.px(6)) / (Theme.line(38) + Theme.px(8)))

    glyph: timer.paused ? "pause" : "timer"
    title: i18n("Timer")
    subtitle: timer.over ? timer.title : timer.active ? timer.leftText : i18n("Set one")
    detail: timer.active ? timer.detail : i18n("Click to set it")
    progress: timer.active && !timer.over ? timer.progress : -1
    accent: timer.over || timer.paused ? Theme.sand : Theme.progress
    active: timer.active
    actions: choosing ? [] : timer.active ? [
        {
            "glyph": "close",
            "text": i18n("Stop the timer"),
            "enabled": enabled,
            "run": () => timer.stop()
        }
    ] : []
    // The usual ones start at once, for the others there is the view with the wheel.
    choices: timer.over ? [
        {
            "glyph": "check",
            "text": i18n("Done"),
            "run": () => timer.stop()
        }
    ] : timer.active ? [
        {
            "glyph": timer.paused ? "play" : "pause",
            "text": timer.paused ? i18n("Resume") : i18n("Pause"),
            "run": () => timer.togglePause()
        },
        {
            "glyph": "plus",
            "text": i18n("Five more minutes"),
            "label": i18nc("minutes", "%1 min", 5),
            "run": () => timer.addMinutes(5)
        },
        {
            "glyph": "close",
            "text": i18n("Stop the timer"),
            "label": i18n("Stop"),
            "run": () => timer.stop()
        }
    ] : [5, 10, 20].slice(0, Math.max(1, places - 1)).map((minutes) => ({
        "text": i18np("%1 minute", "%1 minutes", minutes),
        "label": i18nc("minutes", "%1 min", minutes),
        "run": () => app.startTimer(minutes)
    })).concat({
        "glyph": width >= Theme.px(260) ? "" : "more",
        "text": i18n("Set another one"),
        "label": i18nc("another number of minutes", "Other"),
        "run": () => app.setTimer()
    })
    onTriggered: {
        if (timer.over)
            timer.stop();
        else if (timer.active)
            timer.togglePause();
        else
            app.setTimer();
    }
}
