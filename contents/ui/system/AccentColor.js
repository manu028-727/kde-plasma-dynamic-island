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
