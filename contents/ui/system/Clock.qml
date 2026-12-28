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
