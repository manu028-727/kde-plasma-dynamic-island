.pragma library

// playerctld registers as a player, but only repeats another one. When that one quits, Plasma
// (6.8 at least) keeps what playerctld said last, "playing" included, and stops listening to it.
function isReal(player) {
    return !!player && player.objectName !== "playerctld";
}

// The same choice as Plasma's: the one that plays, else the one shown last, else any.
function choose(players, last, isPlaying) {
    const real = players.filter(isReal);
    const kept = real.includes(last) ? last : null;
    if (kept && isPlaying(kept))
        return kept;

    return real.find(isPlaying) ?? kept ?? real[0] ?? null;
}
