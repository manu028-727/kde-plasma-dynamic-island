.pragma library

// What is in the pill and what in the bubble next to it.
//
// An activity is { key, active, priority, lasts, ringFit }. Only those that last can share the
// island. ringFit says how well a ring alone can show it: a timer needs nothing else, a song
// would lose its title.

function pairOf(first, second) {
    return [first, second].sort().join("|");
}

// options: { enabled, allowed: key => whether it may be in the bubble, hidden: the key that was
// pushed aside, swapped: the pair that the user has turned around }. Returns the keys.
function choose(all, options) {
    const active = all.filter((one) => one.active).sort((a, b) => b.priority - a.priority);
    const none = { "pill": active[0]?.key ?? "", "bubble": "", "partner": "" };
    if (!options.enabled)
        return none;

    // What was pushed aside is only shown when there is nothing else.
    const others = active.filter((one) => one.lasts && one.key !== options.hidden);
    const lasting = others.length > 0 ? others : active.filter((one) => one.lasts);
    const visible = active.filter((one) => !one.lasts || lasting.includes(one));
    const top = visible[0];
    const alone = { "pill": top?.key ?? "", "bubble": "", "partner": "" };
    if (lasting.length < 2)
        return alone;

    // The two most important ones. The one that a ring can show better goes into the bubble.
    const two = lasting.slice(0, 2);
    let bubble = two[0].ringFit > two[1].ringFit ? two[0] : two[1];
    let pill = bubble === two[0] ? two[1] : two[0];
    if (options.swapped === pairOf(bubble.key, pill.key))
        [bubble, pill] = [pill, bubble];

    if (!options.allowed(bubble.key))
        [bubble, pill] = [pill, bubble];

    if (!options.allowed(bubble.key))
        return alone;

    // Something short, such as the volume, only takes the pill.
    return { "pill": top.lasts ? pill.key : top.key, "bubble": bubble.key, "partner": pill.key };
}
