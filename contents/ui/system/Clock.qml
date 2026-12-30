import QtQuick

// The time and date, as the system writes them.
Item {
    id: clock

    // Off while nobody sees it.
    property bool watched: true
    property date fallbackNow: new Date()
    readonly property date now: plasmaClock.item?.dateTime ?? fallbackNow
    readonly property string time: Qt.locale().toString(now, Qt.locale().timeFormat(Locale.ShortFormat))
    // Qt's format codes. Translate it if day and month go the other way round.
    readonly property string date: Qt.locale().toString(now, i18nc("a short date, as in Mon 28 Dec", "ddd d MMM"))

    // How long something takes or has taken, in minutes, or roughly: "2 d" for "2 d 13 h".
    function duration(milliseconds, roughly) {
        const minutes = Math.max(0, Math.round(milliseconds / 60000));
        const hours = Math.floor(minutes / 60);
        const days = Math.floor(hours / 24);
        if (roughly && hours > 0)
            return days > 0 ? i18nc("days", "%1 d", days) : i18nc("hours", "%1 h", hours);
        if (days > 0)
            return i18nc("days and hours", "%1 d %2 h", days, hours % 24);
        return hours > 0 ? i18nc("hours and minutes", "%1 h %2 min", hours, minutes % 60) : i18nc("minutes", "%1 min", minutes);
    }

    Optional {
        id: plasmaClock

        backend: "Clock"
    }

    // For Plasma versions without that clock.
    Timer {
        interval: 1
        running: plasmaClock.ready && !plasmaClock.item && clock.watched
        repeat: true
        onTriggered: {
            clock.fallbackNow = new Date();
            interval = 60050 - Date.now() % 60000;
        }
    }
}
