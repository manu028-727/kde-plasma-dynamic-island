import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

// The right-click menu of the pill and the bubble. A native menu, because their own windows are
// too small for one.
PlasmaExtras.Menu {
    id: menu

    required property var app
    readonly property bool locked: Plasmoid.configuration.positionLocked === true
    readonly property bool timerRunning: app.focusTimer.active

    PlasmaExtras.MenuItem {
        text: i18n("Control center")
        icon: "configure-shortcuts"
        onClicked: menu.app.island.showControlCenter()
    }

    PlasmaExtras.MenuItem {
        visible: menu.app.activities.bubbleKey !== ""
        text: i18n("Swap pill and bubble")
        icon: "exchange-positions"
        onClicked: menu.app.activities.swap()
    }

    PlasmaExtras.MenuItem {
        text: menu.timerRunning ? i18n("Stop the timer") : i18np("Focus for %1 minute", "Focus for %1 minutes", menu.app.focusTimer.focusMinutes)
        icon: menu.timerRunning ? "media-playback-stop" : "chronometer-start"
        onClicked: menu.timerRunning ? menu.app.focusTimer.stop() : menu.app.focusTimer.start("focus")
    }

    PlasmaExtras.MenuItem {
        text: menu.app.plainTimer.active ? i18n("Stop the plain timer") : i18n("Set a timer…")
        icon: menu.app.plainTimer.active ? "media-playback-stop" : "player-time"
        onClicked: menu.app.plainTimer.active ? menu.app.plainTimer.stop() : menu.app.setTimer()
    }

    PlasmaExtras.MenuItem {
        visible: menu.app.microphone.available
        text: menu.app.microphone.muted ? i18n("Unmute the microphone") : i18n("Mute the microphone")
        icon: menu.app.microphone.muted ? "microphone-sensitivity-high" : "microphone-sensitivity-muted"
        onClicked: menu.app.microphone.toggleMute()
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        text: i18n("Settings…")
        icon: "configure"
        onClicked: menu.app.openSettings()
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        text: i18n("Lock position")
        checkable: true
        checked: menu.locked
        onClicked: Plasmoid.configuration.positionLocked = !menu.locked
    }

    PlasmaExtras.MenuItem {
        text: i18n("Reset position")
        icon: "edit-undo"
        enabled: !menu.locked
        onClicked: menu.app.resetPosition()
    }
}
