import QtQuick
import "../system/DeviceKind.js" as DeviceKind
import "../theme"

// What the pill can show while nothing is going on. Each is { text, ring, color, glyph, hands,
// picture }: a ring goes from 0 to 1, or is less than 0 for none. What there isn't, such as the
// battery of a computer without one, is null. All of it is known anyway, nothing here asks for it.
QtObject {
    id: things

    required property var app
    // The names from the settings, "" for nothing.
    property string left: ""
    property string right: ""

    // Whatever has been chosen, nothing of it is shown now.
    property bool hidden: false

    readonly property var leftThing: hidden ? null : thing(left)
    readonly property var rightThing: hidden ? null : thing(right)

    // ---- As the pill has room for it: a round picture, a text, and something small at the end ----

    // A single one is always in the first place.
    readonly property var first: leftThing ?? rightThing
    readonly property var last: leftThing ? rightThing : null
    // Next to a picture without a text of its own, the other one's text is the main thing.
    readonly property bool joined: first !== null && last !== null && first.text === "" && last.ring < 0 && last.picture === ""
    readonly property var visual: first && (first.ring >= 0 || first.picture !== "") ? first : null
    readonly property string text: joined ? last.text : first?.text ?? ""
    readonly property var end: joined ? null : last

    function made(values) {
        return Object.assign({
            "text": "",
            "ring": -1,
            "color": Theme.progress,
            "glyph": "",
            "hands": false,
            "picture": ""
        }, values);
    }

    function thing(name) {
        const clock = app.clock;
        const power = app.power;
        if (name === "time")
            return made({ "text": clock.time });
        if (name === "date")
            return made({ "text": clock.date });
        // How much of it has passed.
        if (name === "day")
            return made({ "ring": (clock.now.getHours() * 60 + clock.now.getMinutes()) / 1440, "hands": true });
        if (name === "battery" || name === "auto" && power.hasBattery)
            return !power.hasBattery ? null : made({ "text": i18nc("a percentage", "%1%", power.percent), "ring": power.percent / 100, "color": power.low ? Theme.coral : Theme.mint, "glyph": power.pluggedIn ? "bolt" : "battery" });
        if (name === "auto")
            return thing("date");
        if (name === "phone")
            return ofPhone();
        if (name === "headphones")
            return ofHeadphones();
        if (name === "volume")
            return !app.audio.available ? null : made({ "text": i18nc("a percentage", "%1%", app.audio.percent), "ring": app.audio.muted ? 0 : Math.min(1, app.audio.percent / 100), "glyph": app.audio.muted ? "speaker-off" : "speaker" });
        if (name === "layout")
            return app.keyboardLayouts.count < 2 ? null : made({ "text": app.keyboardLayouts.shortName.toUpperCase() });
        if (name === "picture")
            return made({ "picture": String(app.session.face), "glyph": "user" });

        return null;
    }

    // Also the last that was known, if it isn't in reach. The one that is there comes first.
    function ofPhone() {
        const phones = app.kdeConnect.devices.filter((device) => DeviceKind.isMobile(device.type) && app.kdeConnect.chargeOf(device) >= 0);
        const phone = phones.find((device) => device.reachable) ?? phones[0];
        if (!phone)
            return null;

        const charge = app.kdeConnect.chargeOf(phone);
        const color = !phone.reachable ? Theme.textFaint : phone.charging ? Theme.mint : charge <= 15 ? Theme.coral : Theme.progress;
        return made({ "text": i18nc("a percentage", "%1%", charge), "ring": charge / 100, "color": color, "glyph": DeviceKind.glyph(phone.type) });
    }

    function ofHeadphones() {
        const device = app.bluetooth.paired.find((one) => one.connected && one.battery >= 0);
        return !device ? null : made({ "text": i18nc("a percentage", "%1%", device.battery), "ring": device.battery / 100, "color": device.battery <= 15 ? Theme.coral : Theme.progress, "glyph": device.glyph });
    }
}
