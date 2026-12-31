import QtQuick
import ".."
import "../theme"

// Setting a plain timer. Only there while it is open.
ActivityProvider {
    id: provider

    required property var app

    key: "setup"
    active: app.settingTimer
    priority: 50
    title: i18n("Timer")
    subtitle: i18n("How long?")
    visualComponent: Component {
        Item {
            Glyph {
                anchors.centerIn: parent
                name: "timer"
                size: Theme.px(17)
                color: Theme.text
            }
        }
    }
    expandedSize: Qt.size(Theme.px(360), Theme.px(66) + 2 * Theme.buttonHeight + Theme.px(32))
    expandedComponent: Component {
        TimerSetup {
            app: provider.app
        }
    }
}
