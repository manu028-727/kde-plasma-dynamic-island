.pragma library
.import "DeviceKind.js" as DeviceKind

// Everything with a battery, from all who know of one: { name, glyph, percent, charging, detail,
// from, id }, where from is "computer", "device", "bluetooth" or "phone".

// What the system calls a battery: "Mouse", "Headset", "Gaming Input".
function glyphFor(type) {
    const known = DeviceKind.glyphFor(String(type || "").toLowerCase().replace(/\s+/g, "-").replace("headphone", "headphones").replace("gaming-input", "gaming"));
    return known === "bluetooth" ? "battery" : known;
}

function sameName(left, right) {
    const plain = function(name) {
        return String(name || "").toLowerCase().replace(/[^\p{L}\p{N}]/gu, "");
    };
    return plain(left) !== "" && plain(left) === plain(right);
}

// computer is null if it has none. Many headphones are known to the system and to Bluetooth, but
// only once to whoever wears them.
function together(computer, devices, bluetooth, phones) {
    const all = computer ? [computer] : [];
    devices.concat(bluetooth, phones).forEach(function(one) {
        if (one.percent < 0 || all.some(function(other) { return sameName(other.name, one.name); }))
            return;

        all.push(one);
    });
    return all;
}

// The one to worry about first: whatever isn't charging, and has the least.
function lowest(all) {
    return all.reduce(function(worst, one) {
        if (!worst || worst.charging && !one.charging)
            return one;

        return worst.charging === one.charging && one.percent < worst.percent ? one : worst;
    }, null);
}
