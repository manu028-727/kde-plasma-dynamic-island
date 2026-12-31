import QtQuick
import "../theme"

// Both timers: the one for focusing, with its breaks, and the plain one for anything else. It sets
// one, and shows how it is going. If both run, it shows the one that is over first, and a button
// changes to the other one.
ButtonTile {
    id: tile

    readonly property var focusing: app.focusTimer
    readonly property var plain: app.plainTimer
    readonly property bool both: focusing.active && plain.active
    property bool turned: false
    // null while none is set.
    readonly property var timer: !both ? focusing.active ? focusing : plain.active ? plain : null : focusFirst !== turned ? focusing : plain
    readonly property bool focusFirst: both && (focusing.over || !plain.over && (plain.paused && !focusing.paused || plain.paused === focusing.paused && focusing.remaining <= plain.remaining))
    // How many times fit next to each other without being cut off.
    readonly property int places: Math.floor((width - 2 * Theme.tilePadding + Theme.px(6)) / (Theme.line(38) + Theme.px(8)))

    onBothChanged: turned = false

    function stopText(one) {
        return !both ? i18n("Stop the timer") : one === focusing ? i18n("Stop the focus timer") : i18n("Stop the plain timer");
    }

    function stopping(one) {
        return {
            "glyph": "close",
            "text": stopText(one),
            "run": () => one.stop()
        };
    }

    readonly property var starting: ({
        "glyph": "focus",
        "text": i18np("Focus for %1 minute", "Focus for %1 minutes", focusing.focusMinutes),
        "label": i18nc("minutes", "%1 min", focusing.focusMinutes),
        "run": () => focusing.start("focus")
    })
    readonly property var turning: ({
        "glyph": "swap",
        "text": i18n("Show the other timer"),
        "run": () => tile.turned = !tile.turned
    })

    glyph: timer === null ? "timer" : timer.paused ? "pause" : timer.plain ? "timer" : timer.over ? "focus" : timer.kind === "break" ? "cup" : "hands"
    title: timer === null || timer.plain ? i18n("Timer") : timer.title
    subtitle: timer === null ? i18n("Set one") : timer.over ? timer.plain ? timer.title : timer.detail : timer.leftText
    detail: timer === null ? i18n("Click to set it") : timer.over && !timer.plain ? "" : timer.detail
    progress: timer !== null && !timer.over ? timer.progress : -1
    accent: timer === null ? Theme.progress : timer.over || timer.paused ? Theme.sand : timer.kind === "break" ? Theme.mint : Theme.progress
    active: timer !== null
    // Large enough, it has them all as buttons of their own.
    actions: choosing ? [] : timer === null ? [starting, {
        "glyph": "cup",
        "text": i18n("Start a break"),
        "run": () => focusing.start("break")
    }] : both ? [turning, stopping(timer), stopping(timer === focusing ? plain : focusing)] : [stopping(timer), timer.plain ? starting : {
        "glyph": "timer",
        "text": i18n("Set a plain timer"),
        "run": () => app.setTimer()
    }]
    choices: timer === null ? [starting].concat([5, 10, 20].slice(0, Math.max(1, places - 2)).map((minutes) => ({
        "text": i18np("%1 minute", "%1 minutes", minutes),
        "label": i18nc("minutes", "%1 min", minutes),
        "run": () => app.startTimer(minutes)
    })), {
        "glyph": width >= Theme.px(260) ? "" : "more",
        "text": i18n("Set another one"),
        "label": i18nc("another number of minutes", "Other"),
        "run": () => app.setTimer()
    }) : (both ? [turning] : []).concat(timer.over ? [timer.plain ? {
        "glyph": "check",
        "text": i18n("Done"),
        "run": () => timer.stop()
    } : {
        "glyph": timer.kind === "break" ? "focus" : "cup",
        "text": timer.kind === "break" ? i18n("Focus") : i18n("Break"),
        "run": () => timer.start(timer.kind === "break" ? "focus" : "break")
    }].concat(timer.plain ? [] : [{
        "glyph": "close",
        "text": i18n("Done"),
        "run": () => timer.stop()
    }]) : [{
        "glyph": timer.paused ? "play" : "pause",
        "text": timer.paused ? i18n("Resume") : i18n("Pause"),
        "run": () => timer.togglePause()
    }, {
        "glyph": "plus",
        "text": i18n("Five more minutes"),
        "label": i18nc("minutes", "%1 min", 5),
        "run": () => timer.addMinutes(5)
    }, Object.assign(stopping(timer), {
        "label": i18n("Stop")
    })])
    onTriggered: {
        if (timer === null)
            app.setTimer();
        else if (!timer.over)
            timer.togglePause();
        else if (timer.plain)
            timer.stop();
        else
            timer.start(timer.kind === "break" ? "focus" : "break");
    }
}
