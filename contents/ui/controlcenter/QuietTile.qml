import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../theme"

// Plasma's "Do not disturb". A click ends it, or asks for how long.
ButtonTile {
    id: tile

    readonly property var popups: app.popups
    readonly property bool forGood: popups.quietUntil !== null && popups.quietUntil.getTime() - popups.now > 30 * 86400000

    // The menu gives the focus back, and only the keyboard needs to see that.
    property bool byMouse: false

    function timeOf(date) {
        return date.toLocaleTimeString(Qt.locale(), Locale.ShortFormat);
    }

    function endOf(date) {
        const time = timeOf(date);
        const today = new Date(popups.now).toDateString() === date.toDateString();
        return today ? i18n("Until %1", time) : i18n("Until tomorrow, %1", time);
    }

    function start(until) {
        popups.beQuiet(until);
    }

    glyph: popups.quiet ? "bell-off" : "bell"
    title: i18n("Do not disturb")
    titleShort: i18nc("short for Do not disturb", "Quiet")
    subtitle: popups.quietUntil !== null ? forGood ? i18n("On") : endOf(popups.quietUntil) : popups.quietByApplication ? i18n("On") : i18n("Off")
    subtitleShort: popups.quietUntil !== null && !forGood ? i18n("Until %1", timeOf(popups.quietUntil)) : ""
    active: popups.quiet
    accent: Theme.sand
    toggles: true
    onTriggered: popups.quiet ? popups.beLoud() : menu.popup(tile, 0, tile.height + Theme.px(4))
    onPressed: byMouse = true

    QQC2.Menu {
        id: menu

        onAboutToShow: tile.app.island.menuOpen = true
        onAboutToHide: tile.app.island.menuOpen = false
        onClosed: {
            if (tile.byMouse)
                tile.focus = false;

            tile.byMouse = false;
        }

        PlasmaMenuItem {
            text: i18n("For one hour")
            onTriggered: tile.start(new Date(Date.now() + 3600000))
        }

        PlasmaMenuItem {
            text: i18n("Until tomorrow morning")
            onTriggered: {
                const morning = new Date();
                morning.setDate(morning.getDate() + 1);
                morning.setHours(6, 0, 0, 0);
                tile.start(morning);
            }
        }

        PlasmaMenuItem {
            text: i18n("Until I switch it off")
            onTriggered: {
                // As Plasma does it.
                const later = new Date();
                later.setFullYear(later.getFullYear() + 1);
                tile.start(later);
            }
        }
    }
}
