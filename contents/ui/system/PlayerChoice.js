.pragma library

// playerctld registers as a player, but only repeats another one. When that one quits, Plasma
// (6.8 at least) keeps what playerctld said last, "playing" included, and stops listening to it.
function isReal(player) {
    return !!player && player.objectName !== "playerctld";
}

// KDE Connect adds the players of other devices here as if they were on this computer.
function isLocal(player) {
    return isReal(player) && !isRemote(player);
}

function isRemote(player) {
    return String(player.objectName ?? "").startsWith("kdeconnect.");
}

// They are called "Firefox - My phone". The name of one device can end like that of another.
function deviceOf(player, names) {
    const said = String(player.identity ?? "");
    return names.filter((name) => name.length > 0 && said.endsWith(" - " + name)).sort((a, b) => b.length - a.length)[0] ?? "";
}

function nameWithout(device, identity) {
    return device.length > 0 && identity.endsWith(" - " + device) ? identity.slice(0, -device.length - 3) : identity;
}

// The players of a device, those that say most first. Browsers often come twice, with and
// without the artist and the picture. Then only one of the two.
function ofDevice(players, device, names, isPlaying) {
    if (device === "")
        return [];

    const kept = [];
    players.filter((player) => isReal(player) && isRemote(player) && deviceOf(player, names) === device).forEach((player) => {
        const twin = kept.findIndex((other) => sameSong(player, other) || sameName(player, other));
        if (twin < 0)
            kept.push(player);
        else if (isBetter(player, kept[twin], isPlaying))
            kept[twin] = player;

    });
    return kept.sort((a, b) => detail(b) - detail(a));
}

// With the same song, it doesn't matter which one plays: they stop one after the other.
function isBetter(one, other, isPlaying) {
    if (!sameSong(one, other) && isPlaying(one) !== isPlaying(other))
        return isPlaying(one);

    return detail(one) > detail(other);
}

function detail(player) {
    return (player.artist ? 2 : 0) + (String(player.artUrl ?? "") ? 2 : 0) + (player.length > 0 ? 1 : 0) + (player.track ? 1 : 0);
}

function sameName(one, other) {
    return String(one.identity ?? "").toLowerCase() === String(other.identity ?? "").toLowerCase();
}

function sameSong(one, other) {
    const [a, b] = [one.track ?? "", other.track ?? ""];
    return a.length > 0 && b.length > 0 && (a.includes(b) || b.includes(a));
}

// The one picked by hand, as long as it is there. Else the same choice as Plasma's: the one that
// plays, else the one shown last, else any.
function choose(players, last, isPlaying, picked) {
    const real = players.filter(isReal);
    if (picked && real.includes(picked))
        return picked;

    const kept = real.includes(last) ? last : null;
    if (kept && isPlaying(kept))
        return kept;

    return real.find(isPlaying) ?? kept ?? real[0] ?? null;
}

// The one after this among those that have something to show, or null if there is no other.
function after(players, current, isShown) {
    const others = players.filter((player) => isReal(player) && (player === current || isShown(player)));
    const next = others[(others.indexOf(current) + 1) % others.length];
    return next && next !== current ? next : null;
}
