.pragma library

// A spring that can be asked where it will be after any time step. It keeps its speed when
// the target changes, so a movement can be turned around halfway without a hitch.

// How much to damp a movement over a distance so that it swings past the target by
// `ratio` of it, but never by more than `limit`.
function dampingFor(distance, ratio, limit) {
    const overshoot = Math.min(ratio, limit / Math.max(1, Math.abs(distance)));
    if (overshoot <= 0)
        return 1;

    const log = Math.log(overshoot);
    return Math.min(1, -log / Math.sqrt(Math.PI * Math.PI + log * log));
}

// state is { x, v }. swing is the time of one full oscillation, in seconds.
function advance(state, target, seconds, swing, damping) {
    const w = 2 * Math.PI / swing;
    const d = state.x - target;
    const v = state.v;
    if (damping >= 1) {
        const e = Math.exp(-w * seconds);
        const b = v + w * d;
        return { "x": target + (d + b * seconds) * e, "v": (v - w * b * seconds) * e };
    }
    const wd = w * Math.sqrt(1 - damping * damping);
    const e = Math.exp(-damping * w * seconds);
    const b = (v + damping * w * d) / wd;
    const c = Math.cos(wd * seconds);
    const s = Math.sin(wd * seconds);
    return { "x": target + e * (d * c + b * s), "v": e * (v * c - (d * wd + damping * w * b) * s) };
}

// The same for something that has to start softly as well: the spring follows a point that is
// itself on its way to the target, instead of pulling with full force at once. state also has
// that point as `lead`. lag is how far the point is behind, in seconds.
function follow(state, target, seconds, swing, damping, lag) {
    const steps = Math.max(1, Math.ceil(seconds * 480));
    const part = seconds / steps;
    const pull = 1 - Math.exp(-part / lag);
    let { x, v, lead } = state;
    for (let i = 0; i < steps; ++i) {
        lead += (target - lead) * pull;
        ({ x, v } = advance({ "x": x, "v": v }, lead, part, swing, damping));
    }
    return { "x": x, "v": v, "lead": lead };
}

// A curve from 0 to 1 with these two handles, as in CSS.
function curve(time, x1, y1, x2, y2) {
    if (time <= 0 || time >= 1)
        return time <= 0 ? 0 : 1;

    const at = (a, b, s) => 3 * (1 - s) * (1 - s) * s * a + 3 * (1 - s) * s * s * b + s * s * s;
    let low = 0;
    let high = 1;
    for (let i = 0; i < 24; ++i) {
        const middle = (low + high) / 2;
        if (at(x1, x2, middle) < time)
            low = middle;
        else
            high = middle;
    }
    return at(y1, y2, (low + high) / 2);
}

function atRest(state, target) {
    return Math.abs(state.x - target) < 0.3 && Math.abs(state.v) < 12;
}
