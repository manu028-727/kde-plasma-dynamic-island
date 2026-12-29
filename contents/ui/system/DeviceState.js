.pragma library

// What is known about the devices of KDE Connect while they are away: { id: { charge, at } }.

// A device that hasn't been seen for this long says nothing about its battery any more.
const TOO_OLD = 7 * 86400000;
const AT_MOST = 20;

function parse(text) {
    let raw = null;
    try {
        raw = JSON.parse(String(text || "null"));
    } catch (error) {
        return {};
    }
    const known = {};
    Object.keys(raw && typeof raw === "object" ? raw : {}).forEach((id) => {
        const charge = Number(raw[id]?.charge);
        const at = Number(raw[id]?.at);
        if (charge >= 0 && charge <= 100 && at > 0)
            known[id] = { "charge": Math.round(charge), "at": at };

    });
    return known;
}

// With this device as it is now, and without what is too old to be of use.
function remember(known, id, charge, now) {
    const all = Object.assign({}, known, { [id]: { "charge": charge, "at": now } });
    const fresh = Object.keys(all).filter((one) => now - all[one].at < TOO_OLD).sort((a, b) => all[b].at - all[a].at).slice(0, AT_MOST);
    const next = {};
    fresh.forEach((one) => next[one] = all[one]);
    return next;
}

// The charge of KDE Connect's battery, -1 if there is none or nobody knows.
// Older versions (24.08) have no hasBattery: there, only the charge says it.
function chargeOf(battery) {
    return battery && battery.hasBattery !== false && battery.charge >= 0 ? battery.charge : -1;
}

// Those that are there first, then the paired ones, by name.
function sorted(devices) {
    const rank = (device) => (device.reachable ? 2 : 0) + (device.paired ? 1 : 0);
    return devices.slice().sort((a, b) => rank(b) - rank(a) || a.name.localeCompare(b.name));
}
