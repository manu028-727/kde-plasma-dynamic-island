.pragma library

// The colour that stands out in a picture, bright enough to read on the black island.
// pixels are red, green, blue and alpha, one after the other, from 0 to 255. Returns
// { h, s, l } from 0 to 1, or null if the picture has no colour to speak of.
//
// The hues are sorted into buckets first. Averaging the whole picture would turn blue and
// orange, a common pair on album covers, into a brown that isn't in it.
const BUCKETS = 12;

function hueOf(r, g, b, max, chroma) {
    let hue = 0;
    if (max === r)
        hue = ((g - b) / chroma + 6) % 6;
    else if (max === g)
        hue = (b - r) / chroma + 2;
    else
        hue = (r - g) / chroma + 4;
    return hue / 6;
}

function pick(pixels) {
    const buckets = [];
    for (let i = 0; i < BUCKETS; ++i)
        buckets.push({ "weight": 0, "x": 0, "y": 0, "s": 0 });

    let counted = 0;
    for (let i = 0; i + 3 < pixels.length; i += 4) {
        if (pixels[i + 3] < 128)
            continue;

        ++counted;
        const r = pixels[i] / 255;
        const g = pixels[i + 1] / 255;
        const b = pixels[i + 2] / 255;
        const max = Math.max(r, g, b);
        const min = Math.min(r, g, b);
        const chroma = max - min;
        // Greys, and shadows whose hue is mostly noise.
        if (chroma < 0.12 || max < 0.16)
            continue;

        const hue = hueOf(r, g, b, max, chroma);
        const weight = chroma * chroma;
        const bucket = buckets[Math.floor(hue * BUCKETS) % BUCKETS];
        bucket.weight += weight;
        bucket.x += Math.cos(hue * 2 * Math.PI) * weight;
        bucket.y += Math.sin(hue * 2 * Math.PI) * weight;
        bucket.s += chroma / (1 - Math.abs(max + min - 1) || 1) * weight;
    }

    let best = null;
    for (let i = 0; i < BUCKETS; ++i) {
        // Together with its neighbours, so a hue on the border of two isn't cut in half.
        const near = [buckets[(i + BUCKETS - 1) % BUCKETS], buckets[i], buckets[(i + 1) % BUCKETS]];
        const sum = { "weight": 0, "x": 0, "y": 0, "s": 0 };
        near.forEach(function(bucket, n) {
            const share = n === 1 ? 1 : 0.5;
            sum.weight += bucket.weight * share;
            sum.x += bucket.x * share;
            sum.y += bucket.y * share;
            sum.s += bucket.s * share;
        });
        if (!best || sum.weight > best.weight)
            best = sum;
    }
    if (counted === 0 || best.weight / counted < 0.004)
        return null;

    return {
        "h": (Math.atan2(best.y, best.x) / (2 * Math.PI) + 1) % 1,
        "s": Math.max(0.5, Math.min(0.95, best.s / best.weight)),
        "l": 0.68
    };
}

// ---- As an accent of the whole island ----

// How bright a colour is to the eye, from 0 to 1, as in the rules for readable web pages.
function luminance(r, g, b) {
    const linear = [r, g, b].map(function(part) {
        return part <= 0.03928 ? part / 12.92 : Math.pow((part + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
}

function contrast(one, other) {
    const high = Math.max(one, other);
    const low = Math.min(one, other);
    return (high + 0.05) / (low + 0.05);
}

// With this, a colour can be read on the lightest thing it stands on, a round button, and dark
// text can be read on it: at least 4.5 to 1.
const READABLE = 0.28;

// The same colour, or as much lighter as it needs to be: as colourful as before, not just mixed
// with white.
function readable(r, g, b) {
    if (luminance(r, g, b) >= READABLE)
        return { "r": r, "g": g, "b": b };

    const max = Math.max(r, g, b);
    const min = Math.min(r, g, b);
    const hue = max === min ? 0 : hueOf(r, g, b, max, max - min);
    const saturation = max === min ? 0 : (max - min) / (1 - Math.abs(max + min - 1));
    for (let lightness = (max + min) / 2; lightness < 1; lightness += 0.01) {
        const parts = fromHsl(hue, saturation, lightness);
        if (luminance(parts[0], parts[1], parts[2]) >= READABLE)
            return { "r": parts[0], "g": parts[1], "b": parts[2] };
    }
    return { "r": 1, "g": 1, "b": 1 };
}

function fromHsl(hue, saturation, lightness) {
    const reach = saturation * Math.min(lightness, 1 - lightness);
    return [0, 8, 4].map(function(shift) {
        const k = (shift + hue * 12) % 12;
        return lightness - reach * Math.max(-1, Math.min(k - 3, 9 - k, 1));
    });
}

// Whether it could be taken for the yellow or the red that ask for attention.
function isSignal(r, g, b) {
    const max = Math.max(r, g, b);
    const min = Math.min(r, g, b);
    if (max - min < 0.2)
        return false;

    const hue = hueOf(r, g, b, max, max - min) * 360;
    return hue < 65 || hue > 350;
}

// A colour as KDE writes it: "61,174,233", sometimes with an alpha, or "#3daee9".
function parse(text) {
    const written = String(text || "").trim();
    const hex = written.match(/^#(?:[0-9a-f]{2})?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i);
    const parts = hex ? hex.slice(1).map(function(part) { return parseInt(part, 16); }) : written.split(",").map(Number);
    if (parts.length < 3 || parts.length > 4 || !parts.every(function(part) { return part >= 0 && part <= 255; }) || !hex && written.length < 5)
        return null;

    return { "r": parts[0] / 255, "g": parts[1] / 255, "b": parts[2] / 255 };
}
