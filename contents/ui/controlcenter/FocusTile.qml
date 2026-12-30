import QtQuick
import "../theme"

// Starts the focus timer, and shows how it is going.
ButtonTile {
    readonly property var timer: app.focusTimer

    glyph: timer.paused ? "pause" : timer.kind === "break" && timer.active ? "cup" : timer.active && !timer.over ? "hands" : "focus"
    title: timer.active ? timer.title : i18n("Focus")
    subtitle: timer.over ? timer.detail : timer.active ? timer.leftText : i18np("%1 minute", "%1 minutes", timer.focusMinutes)
    subtitleShort: timer.over ? i18np("%1 minute", "%1 minutes", timer.lengthMinutes) : ""
    detail: timer.active ? timer.over ? "" : timer.detail : i18n("Click to start")
    progress: timer.active && !timer.over ? timer.progress : -1
    accent: timer.over || timer.paused ? Theme.sand : timer.kind === "break" ? Theme.mint : Theme.progress
    active: timer.active
    // Large enough, it has them all as buttons of their own.
    actions: choosing ? [] : timer.active ? [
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
    choices: timer.over ? [
        {
            "glyph": timer.kind === "break" ? "focus" : "cup",
            "text": timer.kind === "break" ? i18n("Focus") : i18n("Break"),
            "run": () => timer.start(timer.kind === "break" ? "focus" : "break")
        },
        {
            "glyph": "close",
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
    ] : [
        {
            "glyph": "focus",
            "text": i18np("Focus for %1 minute", "Focus for %1 minutes", timer.focusMinutes),
            "label": i18nc("minutes", "%1 min", timer.focusMinutes),
            "run": () => timer.start("focus")
        },
        {
            "glyph": "cup",
            "text": i18n("Start a break"),
            "label": i18nc("minutes", "%1 min", timer.breakMinutes),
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
