import QtQuick
import ".."
import "../theme"

// The focus timer. Its ring empties as the time goes by.
ActivityProvider {
    id: provider

    required property var app
    readonly property var timer: app.focusTimer

    key: "timer"
    active: timer.active
    // Once it is over it wants to be seen.
    priority: timer.over ? 420 : 320
    title: timer.over ? timer.title : timer.title + ", " + timer.leftText
    subtitle: timer.detail
    compactText: timer.over ? timer.title : timer.leftText
    measuredText: shownText.replace(/\d/g, "0")
    accent: timer.over || timer.paused ? Theme.sand : timer.kind === "break" ? Theme.mint : Theme.sea
    autoCloseMs: 20000
    dismissable: timer.over
    visualComponent: Component {
        Ring {
            value: provider.timer.over ? 1 : provider.timer.progress
            color: provider.accent

            Glyph {
                anchors.centerIn: parent
                name: provider.timer.paused ? "pause" : provider.timer.kind === "break" ? "cup" : "hands"
                size: Theme.px(15)
                weight: 2.4
                color: provider.accent
            }
        }
    }
    expandedSize: Qt.size(Theme.px(360), timer.over ? Math.max(Theme.px(118), Theme.line(35) + Theme.px(86)) : Theme.px(92))
    expandedComponent: Component {
        TimerExpanded {
            timer: provider.timer
            accent: provider.accent
        }
    }

    function dismiss() {
        timer.stop();
    }
}
