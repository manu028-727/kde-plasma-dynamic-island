import QtQuick
import QtQuick.Controls as QQC2
import ".."

// The menu of a right click on a row: { text, icon, run }
QQC2.Menu {
    id: menu

    required property var app
    property var entries: []

    function open(wanted) {
        entries = wanted;
        if (wanted.length > 0)
            popup();

    }

    onAboutToShow: app.island.menuOpen = true
    onAboutToHide: app.island.menuOpen = false

    Instantiator {
        model: menu.entries.length

        delegate: PlasmaMenuItem {
            required property int index
            readonly property var entry: menu?.entries[index] ?? null

            text: entry?.text ?? ""
            icon.name: entry?.icon ?? ""
            onTriggered: entry.run()
        }

        onObjectAdded: (index, object) => menu.insertItem(index, object)
        onObjectRemoved: (index, object) => menu.removeItem(object)
    }
}
