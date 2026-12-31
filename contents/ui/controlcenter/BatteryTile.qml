import QtQuick
import ".."
import "../theme"

// The batteries of the computer, of the mouse, the headphones and the phone. Small, it shows that of
// the computer, or else the one that is empty first.
ListTile {
    id: tile

    readonly property var power: app.power
    readonly property var all: app.batteries.all
    readonly property var shown: power.hasBattery ? all[0] : app.batteries.lowest

    glyph: power.hasBattery ? power.pluggedIn ? "bolt" : "battery" : full ? "battery" : shown?.glyph ?? "battery"
    title: full ? i18n("Batteries") : power.hasBattery ? power.text : shown?.name ?? i18n("Batteries")
    status: full && power.hasBattery ? [power.text, power.remainingText].filter((text) => text !== "").join(", ") : full ? i18np("%1 device", "%1 devices", all.length) : power.hasBattery ? power.remainingText || (power.pluggedIn ? i18n("Charging") : i18n("Remaining")) : shown?.detail ?? i18n("None found")
    statusShort: power.hasBattery ? power.remainingTime : shown ? i18nc("a percentage", "%1%", shown.percent) : ""
    progress: shown && (power.hasBattery || !full) ? shown.percent / 100 : -1
    accent: shown && shown.percent <= 20 && !shown.charging ? Theme.coral : Theme.mint
    count: all.length
    badge: 0
    rowHeight: Theme.rowHeight
    emptyText: i18n("Nothing with a battery is connected.")
    repeater: rows
    ids: all.map((one) => one.from + one.id)
    actions: [
        {
            "glyph": "settings",
            "text": i18n("Power settings"),
            "run": () => app.session.openSettings("power")
        }
    ]
    onSmallClicked: openList()

    Repeater {
        id: rows

        readonly property var page: tile.pageOf(tile.all)

        // The rows stay when a device comes or goes, and with them the keyboard.
        model: tile.motion.places

        ChoiceRow {
            required property int index
            readonly property var one: rows.page[index] ?? null

            width: parent.width
            height: tile.rowHeight
            plain: true
            chosen: true
            glyph: one?.glyph ?? "battery"
            level: (one?.percent ?? 0) / 100
            title: one?.name ?? ""
            detail: one?.detail ?? ""
            onClicked: {
                if (one.from === "phone")
                    tile.app.showDevice(one.id);
                else
                    tile.app.session.openSettings(one.from === "bluetooth" ? "bluetooth" : "power");
            }
        }
    }
}
