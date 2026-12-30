import QtQuick
import ".."
import "../theme"

// A timer: the one for focus and breaks, or the plain one. Its ring empties as the time goes by.
ActivityProvider {
    id: provider

    required property var timer
    // The plain one is more urgent: something is on the stove.
    readonly property int base: timer.plain ? 325 : 320
    readonly property string symbol: timer.kind === "break" ? "cup" : timer.plain ? "timer" : "hands"

    key: timer.plain ? "plainTimer" : "timer"
    active: timer.active
    // Once it is over it wants to be seen.
    priority: timer.over ? base + 100 : base
    lasts: true
    // Then it has something to say.
    ringFit: timer.over ? 0 : 2
    title: timer.over ? timer.title : timer.title + ", " + timer.leftText
    subtitle: timer.detail
    compactText: timer.over ? timer.title : timer.leftText
    measuredText: shownText.replace(/\d/g, "0")
    accent: timer.over || timer.paused ? Theme.sand : timer.kind === "break" ? Theme.mint : Theme.progress
    autoCloseMs: 20000
    dismissable: timer.over
    visualComponent: Component {
        Ring {
            value: provider.timer.over ? 1 : provider.timer.progress
            color: provider.accent

            Glyph {
                anchors.centerIn: parent
                name: provider.timer.paused ? "pause" : provider.symbol
                size: Theme.px(15)
                weight: 2.4
                color: provider.accent
            }
        }
    }
    // The minutes that are left, or the seconds at the end.
    bubbleComponent: Component {
        Ring {
            value: provider.timer.over ? 1 : provider.timer.progress
            color: provider.accent

            PlasmaLabel {
                readonly property string number: provider.timer.lastMinute ? Math.ceil(provider.timer.remaining / 1000) : Math.ceil(provider.timer.remaining / 60000)

                anchors.centerIn: parent
                visible: !symbol.visible
                text: number
                color: Theme.text
                font.pixelSize: number.length > 2 ? Theme.fontSmall * 0.82 : Theme.fontSmall
                font.weight: Font.Bold
                font.features: ({
                    "tnum": 1
                })
            }

            Glyph {
                id: symbol

                anchors.centerIn: parent
                visible: provider.timer.paused || provider.timer.over
                name: provider.timer.paused ? "pause" : provider.symbol
                size: Theme.px(14)
                weight: 2.4
                color: provider.accent
            }
        }
    }
    expandedSize: Qt.size(Theme.px(360), timer.over ? Math.max(Theme.px(118), Theme.line(35) + Theme.px(86)) : Theme.px(92))
    expandedComponent: Component {
        TimerExpanded {
            timer: provider.timer
            symbol: provider.symbol
            accent: provider.accent
        }
    }

    function pause() {
        timer.togglePause();
    }

    function dismiss() {
        timer.stop();
    }
}
