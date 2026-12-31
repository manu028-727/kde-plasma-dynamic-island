.pragma library

// What KDE Connect says a device is: "phone", "tablet", "desktop", "laptop" or "tv".

function glyph(type) {
    if (type === "desktop" || type === "tv")
        return "display";

    return type === "laptop" || type === "tablet" ? type : "phone";
}

// What Bluetooth says it is, by the name of its icon: "audio-headset", "input-mouse".
function glyphFor(icon) {
    const kinds = {
        "headset": "headphones",
        "headphones": "headphones",
        "audio": "speaker",
        "keyboard": "keyboard",
        "mouse": "mouse",
        "gaming": "gamepad",
        "tablet": "tablet",
        "phone": "phone",
        "computer": "laptop",
        "camera": "camera"
    };
    const words = String(icon || "").split("-");
    // The last word says it best: a headset is "audio-headset".
    const known = words.reverse().find(function(word) {
        return kinds[word] !== undefined;
    });
    return known ? kinds[known] : "bluetooth";
}

// The Bluetooth devices nearby that aren't paired. The ones that were there before stay where they
// are, so that nobody clicks on another one than they meant. New ones only come during a search.
function follow(before, now, searching) {
    const row = function(device) {
        return { "address": device.address, "name": device.name, "glyph": glyphFor(device.icon), "paired": false, "connected": false, "battery": -1 };
    };
    const kept = before.map(function(old) {
        return now.find(function(device) { return device.address === old.address; });
    }).filter(function(device) { return device !== undefined; });
    const fresh = !searching ? [] : now.filter(function(device) {
        return device.near && !kept.includes(device);
    });
    return kept.concat(fresh).map(row);
}

// Where the sound comes out: a device of Plasma's sound list.
function outputGlyph(device) {
    const kind = String((device && device.formFactor) || "");
    if (/head|hands-free/.test(kind))
        return "headphones";

    const name = String((device && device.name) || "");
    if (/tv|monitor/.test(kind) || /hdmi|displayport/i.test(name))
        return "display";

    return /^bluez/.test(name) && kind !== "speaker" ? "headphones" : "speaker";
}

// KDE Connect only runs there while somebody uses it, at least on an iPhone.
function isMobile(type) {
    return type !== "desktop" && type !== "laptop" && type !== "tv";
}
