.pragma library

// Where the island goes: clamping, snapping, growth direction and screen choice.
// Everything here is plain arithmetic on rectangles in global logical pixels, so
// it is covered by tests/island-placement.test.cjs without a Plasma session.
//
// A screen is { name, x, y, width, height }.
// A spot is { x, y }: how far along the free space of a screen the pill sits, from
// 0 (left or top edge) over 0.5 (centred) to 1 (right or bottom edge). The free space
// is what is left after the pill itself. So an island in a corner stays in that corner
// and a centred one stays centred, whatever the resolution, scale or pill width.

const EDGE_GAP = 6;
const SNAP_RADIUS = 32;

function finite(value, fallback) {
    const number = Number(value);
    return value !== null && value !== "" && isFinite(number) ? number : fallback;
}

function clamp(value, low, high) {
    // Something larger than its space is centred in it.
    if (high < low)
        return (low + high) / 2;
    return Math.max(low, Math.min(high, value));
}

// Turns Application.screens (or any list with the same properties) into plain screens.
function screensFrom(list) {
    const out = [];
    const count = list ? list.length : 0;
    for (let i = 0; i < count; ++i) {
        const screen = list[i];
        const width = finite(screen.width, 0);
        const height = finite(screen.height, 0);
        if (width <= 0 || height <= 0)
            continue;
        out.push({
            "name": String(screen.name || ""),
            "x": finite(screen.virtualX, 0),
            "y": finite(screen.virtualY, 0),
            "width": width,
            "height": height
        });
    }
    return out;
}

function findScreen(screens, name) {
    for (let i = 0; i < screens.length; ++i) {
        if (name && screens[i].name === name)
            return screens[i];
    }
    return null;
}

function nearestScreen(screens, pointX, pointY) {
    let nearest = null;
    let nearestDistance = Infinity;
    for (let i = 0; i < screens.length; ++i) {
        const s = screens[i];
        const dx = Math.max(s.x - pointX, 0, pointX - (s.x + s.width - 1));
        const dy = Math.max(s.y - pointY, 0, pointY - (s.y + s.height - 1));
        const distance = dx * dx + dy * dy;
        if (distance < nearestDistance) {
            nearest = s;
            nearestDistance = distance;
        }
    }
    return nearest;
}

// The part of a screen the island may use.
function area(screen) {
    return {
        "left": screen.x + EDGE_GAP,
        "top": screen.y + EDGE_GAP,
        "right": screen.x + screen.width - EDGE_GAP,
        "bottom": screen.y + screen.height - EDGE_GAP
    };
}

function place(spot, screen, width, height) {
    const a = area(screen);
    const freeX = a.right - a.left - width;
    const freeY = a.bottom - a.top - height;
    return {
        "x": Math.round(a.left + (freeX > 0 ? freeX * spot.x : freeX / 2)),
        "y": Math.round(a.top + (freeY > 0 ? freeY * spot.y : freeY / 2))
    };
}

function spotFor(x, y, screen, width, height) {
    const a = area(screen);
    const freeX = a.right - a.left - width;
    const freeY = a.bottom - a.top - height;
    return {
        "x": freeX > 0 ? round(clamp((x - a.left) / freeX, 0, 1)) : 0.5,
        "y": freeY > 0 ? round(clamp((y - a.top) / freeY, 0, 1)) : 0.5
    };
}

function round(fraction) {
    return Math.round(fraction * 1e6) / 1e6;
}

// --- Saved position: which screen the island lives on, and its spot on every screen
// it has been put on.

function emptySaved() {
    return { "screen": "", "spots": {} };
}

function parseSaved(text) {
    const saved = emptySaved();
    let raw = null;
    try {
        raw = JSON.parse(String(text || "null"));
    } catch (e) {
        return saved;
    }
    if (!raw || typeof raw !== "object" || !raw.spots || typeof raw.spots !== "object")
        return saved;

    const names = Object.keys(raw.spots);
    for (let i = 0; i < names.length; ++i) {
        const spot = raw.spots[names[i]];
        const x = spot ? finite(spot.x, NaN) : NaN;
        const y = spot ? finite(spot.y, NaN) : NaN;
        if (!isNaN(x) && !isNaN(y))
            saved.spots[names[i]] = { "x": clamp(x, 0, 1), "y": clamp(y, 0, 1) };
    }
    if (typeof raw.screen === "string" && saved.spots[raw.screen])
        saved.screen = raw.screen;
    else if (Object.keys(saved.spots).length > 0)
        saved.screen = Object.keys(saved.spots)[0];
    return saved;
}

function remember(saved, screenName, spot) {
    const spots = {};
    const names = Object.keys(saved.spots);
    for (let i = 0; i < names.length; ++i)
        spots[names[i]] = saved.spots[names[i]];
    spots[screenName] = { "x": spot.x, "y": spot.y };
    return { "screen": screenName, "spots": spots };
}

function serialize(saved) {
    return JSON.stringify({ "v": 1, "screen": saved.screen, "spots": saved.spots });
}

// The screen and spot to use now. While the island's own screen is unplugged it moves to
// `fallbackName` (or the first screen); the saved value is untouched, so it goes back as
// soon as its screen returns. Null when nothing is saved or there is no screen at all.
function resolve(saved, screens, fallbackName) {
    if (!saved.screen || screens.length === 0)
        return null;

    const own = findScreen(screens, saved.screen);
    if (own)
        return { "screen": own, "spot": saved.spots[own.name], "away": false };

    const other = findScreen(screens, fallbackName) || screens[0];
    return { "screen": other, "spot": saved.spots[other.name] || saved.spots[saved.screen], "away": true };
}

// --- Dragging

// Pulls a distance towards 0 when it gets close: stuck in the inner half of the radius,
// then catching up smoothly, so the island never jumps into or out of the snap.
function magnet(distance, radius) {
    const size = Math.abs(distance);
    const inner = radius / 2;
    if (size >= radius)
        return distance;
    if (size <= inner)
        return 0;
    return (distance < 0 ? -1 : 1) * (size - inner) * radius / (radius - inner);
}

function onSomeScreen(screens, pointX, pointY) {
    for (let i = 0; i < screens.length; ++i) {
        const s = screens[i];
        if (pointX >= s.x && pointX <= s.x + s.width && pointY >= s.y && pointY <= s.y + s.height)
            return true;
    }
    return false;
}

// Follows the pointer to x, y. The pill may straddle two neighbouring screens on its way
// across, but never leaves the visible desktop.
function follow(x, y, width, height, screens) {
    const screen = nearestScreen(screens, x + width / 2, y + height / 2);
    if (!screen)
        return null;

    const covered = onSomeScreen(screens, x, y) && onSomeScreen(screens, x + width, y)
        && onSomeScreen(screens, x, y + height) && onSomeScreen(screens, x + width, y + height);
    const a = area(screen);
    let outX = x;
    let outY = y;
    if (!covered) {
        outX = clamp(x, a.left, a.right - width);
        outY = clamp(y, a.top, a.bottom - height);
    }
    const centre = screen.x + (screen.width - width) / 2;
    outX = centre + magnet(outX - centre, SNAP_RADIUS);
    if (Math.abs(outY - a.top) < SNAP_RADIUS)
        outY = a.top + magnet(outY - a.top, SNAP_RADIUS);
    return { "x": Math.round(outX), "y": Math.round(outY), "screen": screen };
}

// Where the pill comes to rest when it is let go at x, y: fully on one screen.
function settle(x, y, width, height, screens) {
    const screen = nearestScreen(screens, x + width / 2, y + height / 2);
    if (!screen)
        return null;

    const spot = spotFor(x, y, screen, width, height);
    // Exactly centred, not a rounding error away from it.
    if (Math.abs(x - (screen.x + (screen.width - width) / 2)) <= 1)
        spot.x = 0.5;
    const at = place(spot, screen, width, height);
    return { "x": at.x, "y": at.y, "screen": screen, "spot": spot };
}

// --- Opening

// Where something larger opens over the pill: centred on it, moved sideways only as far as
// needed to stay on the screen, down from the top half and up from the bottom half.
//
// With side, "left" or "right", it leaves that much room for the bubble there.
function over(pill, width, height, screen, side, room) {
    const a = area(screen);
    const down = isInTopHalf(pill, screen);
    const left = a.left + (side === "left" ? room : 0);
    const right = a.right - (side === "right" ? room : 0);
    return {
        "x": Math.round(clamp(pill.x + (pill.width - width) / 2, left, right - width)),
        "y": Math.round(clamp(down ? pill.y : pill.y + pill.height - height, a.top, a.bottom - height)),
        "width": width,
        "height": height
    };
}

function isInTopHalf(pill, screen) {
    return pill.y + pill.height / 2 <= screen.y + screen.height / 2;
}

// --- The bubble next to it

// The side of the pill it is on: the preferred one if there is room for it, else the other one,
// or "" if it fits nowhere.
function bubbleSide(pill, size, gap, screen, preferred) {
    const a = area(screen);
    const fits = {
        "right": pill.x + pill.width + gap + size <= a.right,
        "left": pill.x - gap - size >= a.left
    };
    const first = preferred === "left" ? "left" : "right";
    const second = first === "left" ? "right" : "left";
    return fits[first] ? first : fits[second] ? second : "";
}

// Next to the pill, or to what has opened over it: at the edge that doesn't move, the upper one
// in the top half of the screen. apart is how far it has come out, from 0, inside, to 1.
function bubblePlace(shape, size, gap, side, inTopHalf, apart) {
    const way = (gap + size) * apart;
    return {
        "x": side === "left" ? shape.x - way : shape.x + shape.width - size + way,
        "y": inTopHalf ? shape.y : shape.y + shape.height - size,
        "width": size,
        "height": size
    };
}

function union(a, b) {
    const x = Math.min(a.x, b.x);
    const y = Math.min(a.y, b.y);
    return { "x": x, "y": y, "width": Math.max(a.x + a.width, b.x + b.width) - x, "height": Math.max(a.y + a.height, b.y + b.height) - y };
}

// The window for a movement between two shapes, with room for the shape to swing past the
// edges that move. Clicks in that room don't get through, so it is kept to a minimum.
function around(from, to, room) {
    const left = Math.min(from.x, to.x) - (from.x === to.x ? 0 : room);
    const top = Math.min(from.y, to.y) - (from.y === to.y ? 0 : room);
    const right = Math.max(from.x + from.width, to.x + to.width) + (from.x + from.width === to.x + to.width ? 0 : room);
    const bottom = Math.max(from.y + from.height, to.y + to.height) + (from.y + from.height === to.y + to.height ? 0 : room);
    const x = Math.floor(left);
    const y = Math.floor(top);
    return { "x": x, "y": y, "width": Math.ceil(right) - x, "height": Math.ceil(bottom) - y };
}

function holds(outer, inner) {
    return inner.x >= outer.x && inner.y >= outer.y && inner.x + inner.width <= outer.x + outer.width
        && inner.y + inner.height <= outer.y + outer.height;
}

// --- Full screen

// Whether the window on top of a screen's stack is full screen. Checking the top window
// rather than the active one keeps a film covered while you work on another monitor.
function fullScreenOnTop(windows) {
    let top = null;
    for (let i = 0; i < windows.length; ++i) {
        const w = windows[i];
        if (!w || w.minimized)
            continue;
        if (!top || w.order > top.order)
            top = w;
    }
    return top !== null && top.fullScreen === true;
}
