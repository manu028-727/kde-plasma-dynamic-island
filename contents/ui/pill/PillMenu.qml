import org.kde.plasma.extras as PlasmaExtras

// The right-click menu. A native menu, because the pill's own window is too small for one.
PlasmaExtras.Menu {
    id: menu

    property bool locked: false
    property bool canConfigure: true

    signal configureRequested()
    signal lockToggled()
    signal resetRequested()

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
