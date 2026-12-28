import org.kde.plasma.extras as PlasmaExtras

// The right-click menu. A native menu, because the pill's own window is too small for one.
PlasmaExtras.Menu {
    id: menu

    property bool locked: false
    property bool canConfigure: true
    property bool timerRunning: false
    property int focusMinutes: 25

    signal configureRequested()
    signal lockToggled()
    signal resetRequested()
    signal timerRequested()
    signal controlCenterRequested()

    PlasmaExtras.MenuItem {
        text: i18n("Control center")
        icon: "configure-shortcuts"
        onClicked: menu.controlCenterRequested()
    }

    PlasmaExtras.MenuItem {
        text: menu.timerRunning ? i18n("Stop the timer") : i18np("Focus for %1 minute", "Focus for %1 minutes", menu.focusMinutes)
        icon: menu.timerRunning ? "media-playback-stop" : "chronometer-start"
        onClicked: menu.timerRequested()
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        text: i18n("Settings…")
        icon: "configure"
        enabled: menu.canConfigure
        onClicked: menu.configureRequested()
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        text: i18n("Lock position")
        checkable: true
        checked: menu.locked
        onClicked: menu.lockToggled()
    }

    PlasmaExtras.MenuItem {
        text: i18n("Reset position")
        icon: "edit-undo"
        enabled: !menu.locked
        onClicked: menu.resetRequested()
    }
}
