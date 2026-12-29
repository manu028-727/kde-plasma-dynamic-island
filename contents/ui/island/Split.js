.pragma library

// The outline of the pill and the bubble while one comes out of the other: two round shapes that
// hold on to each other with a neck, until it gets too thin.

// How far apart their centres are when the neck breaks, in radii.
const BREAKS = 2.22;

function f(value) {
    return value.toFixed(2);
}

function point(x, y) {
    return f(x) + " " + f(y);
}

// The pill is width by height with its upper left corner at 0, 0. The bubble is as high as the
// pill, on the right, and way pixels out of it. Returns an SVG path.
function outline(width, height, way) {
    const r = height / 2;
    const end = width - r;
    const arc = "A" + f(r) + " " + f(r) + " 0 ";
    const start = "M" + point(r, 0) + "H" + f(end);
    const back = "H" + f(r) + arc + "0 1 " + point(r, 0) + "Z";
    if (way < 0.5)
        return start + arc + "0 1 " + point(end, height) + back;

    const centre = end + way;
    const apart = way / r;
    if (apart >= BREAKS)
        return start + arc + "0 1 " + point(end, height) + back + "M" + point(centre, 0) + arc + "0 1 " + point(centre, height) + arc + "0 1 " + point(centre, 0) + "Z";

    // Where the neck leaves the circles: the thinner it is, the closer to the middle.
    const overlap = apart < 2 ? Math.acos(apart / 2) : 0;
    const thin = Math.max(0, Math.min(1, (apart - 1.1) / (BREAKS - 1.1)));
    const spread = 0.5 * (1 - thin) + 0.1 * thin;
    const angle = overlap + (Math.PI / 2 - overlap) * spread;
    const x1 = end + r * Math.cos(angle);
    const x2 = centre - r * Math.cos(angle);
    const y = r - r * Math.sin(angle);
    const handle = r * Math.min(spread * 2.4, Math.abs(x2 - x1) / height) * Math.min(1, apart);
    const hx = handle * Math.sin(angle);
    const hy = handle * Math.cos(angle);
    return start + arc + "0 1 " + point(x1, y)
        + "C" + point(x1 + hx, y + hy) + " " + point(x2 - hx, y + hy) + " " + point(x2, y)
        + arc + "1 1 " + point(x2, height - y)
        + "C" + point(x2 - hx, height - y - hy) + " " + point(x1 + hx, height - y - hy) + " " + point(x1, height - y)
        + arc + "0 1 " + point(end, height) + back;
}
