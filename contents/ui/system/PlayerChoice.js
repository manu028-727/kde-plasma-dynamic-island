.pragma library

// playerctld registers as a player, but only repeats another one. When that one quits, Plasma
// (6.8 at least) keeps what playerctld said last, "playing" included, and stops listening to it.
function isReal(player) {
    return !!player && player.objectName !== "playerctld";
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
