import QtQuick
import "Batteries.js" as Batteries
import "DeviceKind.js" as DeviceKind

// The batteries of the computer and of everything around it. All of them are known anyway, nothing
// here asks for one.
QtObject {
    id: batteries

    required property Power power
    required property Bluetooth bluetooth
    required property KdeConnect kdeConnect

    readonly property var all: Batteries.together(power.hasBattery ? {
        "name": i18n("Computer"),
        "glyph": "laptop",
        "percent": power.percent,
        "charging": power.pluggedIn,
        "detail": [i18nc("a percentage", "%1%", power.percent), power.remainingText || (power.pluggedIn ? i18n("Charging") : "")].filter((text) => text !== "").join(", "),
        "from": "computer",
        "id": "computer"
    } : null, power.peripherals.map((device) => ({
        "name": device.name,
        "glyph": Batteries.glyphFor(device.type),
        "percent": device.percent,
        "charging": device.charging,
        "detail": device.charging ? i18n("%1%, charging", device.percent) : i18nc("a percentage", "%1%", device.percent),
        "from": "device",
        "id": device.name
    })), bluetooth.paired.filter((device) => device.connected).map((device) => ({
        "name": device.name,
        "glyph": device.glyph,
        "percent": device.battery,
        "charging": false,
        "detail": i18nc("a percentage", "%1%", device.battery),
        "from": "bluetooth",
        "id": device.address
    })), kdeConnect.devices.filter((device) => device.paired !== false).map((device) => ({
        "name": device.name,
        "glyph": DeviceKind.glyph(device.type),
        "percent": kdeConnect.chargeOf(device),
        "charging": device.reachable && device.charging === true,
        "detail": kdeConnect.stateOf(device),
        "from": "phone",
        "id": device.deviceId
    })))
    readonly property var lowest: Batteries.lowest(all)
}
