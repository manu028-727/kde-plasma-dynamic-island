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
