import QtQuick
import "../theme"

// The battery as a ring, or a plug on computers without one.
ButtonTile {
    readonly property var power: app.power

    glyph: !power.hasBattery ? "plug" : power.pluggedIn ? "bolt" : "battery"
    progress: power.hasBattery ? power.percent / 100 : -1
    accent: power.low ? Theme.coral : Theme.mint
    active: !power.hasBattery
    detail: power.remainingText
    actions: [
        {
            "glyph": "settings",
            "text": i18n("Power settings"),
            "run": () => app.session.openSettings("power")
        }
    ]
    onTriggered: app.session.openSettings("power")
}
