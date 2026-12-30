import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("Island")
        icon: "configure"
        source: "settings/IslandPage.qml"
    }

    ConfigCategory {
        name: i18n("Looks")
        icon: "preferences-desktop-color"
        source: "settings/LooksPage.qml"
    }

    ConfigCategory {
        name: i18n("Pill and bubble")
        icon: "view-visible"
        source: "settings/PillPage.qml"
    }

    ConfigCategory {
        name: i18n("Notifications")
        icon: "preferences-desktop-notification-bell"
        source: "settings/NotificationsPage.qml"
    }

    ConfigCategory {
        name: i18n("Control center")
        icon: "dashboard-show"
        source: "settings/TilesPage.qml"
    }
}
