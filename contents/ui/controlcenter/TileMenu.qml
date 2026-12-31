import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../TextUtils.js" as TextUtils

// The menu of a right click on a tile. Small tiles have no room for buttons, so what these would
// do is here, and with it the way to edit the tiles.
QQC2.Menu {
    id: menu

    required property var app
    // Those of the tile: { glyph, text, run }
    property var actions: []
    // "" for a click beside the tiles.
    property string moduleId: ""

    signal hideWanted(string id)

    onAboutToShow: app.island.menuOpen = true
    onAboutToHide: app.island.menuOpen = false

    Instantiator {
        model: menu.actions.length

        delegate: PlasmaMenuItem {
            required property int index
            readonly property var entry: menu?.actions[index] ?? null

            // An "&" would underline the letter after it.
            text: TextUtils.literal(entry?.text).replace(/&/g, "&&")
            enabled: entry?.enabled ?? true
            onTriggered: entry.run()
        }

        onObjectAdded: (index, object) => menu.insertItem(index, object)
        onObjectRemoved: (index, object) => menu.removeItem(object)
    }

    QQC2.MenuSeparator {
        visible: menu.actions.length > 0
        height: visible ? implicitHeight : 0
    }

    PlasmaMenuItem {
        visible: menu.moduleId !== ""
        height: visible ? implicitHeight : 0
        text: i18n("Hide this tile")
        icon.name: "view-hidden"
        onTriggered: menu.hideWanted(menu.moduleId)
    }

    PlasmaMenuItem {
        visible: menu.moduleId !== ""
        height: visible ? implicitHeight : 0
        text: i18n("Change its size")
        icon.name: "transform-scale"
        onTriggered: menu.app.layout.beginResizing(menu.moduleId)
    }

    PlasmaMenuItem {
        text: i18n("Edit tiles")
        icon.name: "document-edit"
        onTriggered: menu.app.layout.beginEdit()
    }
}
