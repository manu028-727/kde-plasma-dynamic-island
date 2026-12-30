const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const { pick, readable, isSignal, luminance, contrast, parse } = load('system/AccentColor.js');
const picture = (...parts) => parts.flatMap(([count, r, g, b, a = 255]) => Array.from({ length: count }, () => [r, g, b, a]).flat());
const hue = (pixels) => Math.round(pick(pixels).h * 360);

test('the colour that stands out wins, not the mixture', () => {
    // Orange sun over a blue sea: an average would be brown.
    assert.ok(Math.abs(hue(picture([200, 246, 140, 60], [300, 20, 40, 90])) - 26) < 6);
    assert.ok(Math.abs(hue(picture([100, 30, 200, 90], [400, 128, 128, 128])) - 141) < 6);
});

test('reds on both sides of zero belong together', () => {
    const h = hue(picture([100, 255, 30, 10], [100, 255, 10, 40]));
    assert.ok(h > 350 || h < 10, `${h}`);
});

test('a picture without colour has no accent', () => {
    assert.equal(pick(picture([500, 200, 200, 204], [76, 20, 20, 22])), null);
    assert.equal(pick(picture([500, 250, 40, 40, 0])), null, 'transparent');
    assert.equal(pick([]), null);
});

test('dark and pale pictures still give something readable on black', () => {
    for (const pixels of [picture([500, 70, 20, 90]), picture([500, 255, 220, 225])]) {
        const { s, l } = plain(pick(pixels));
        assert.ok(s >= 0.5 && s <= 0.95 && l > 0.6, `${s} ${l}`);
    }
});

// The colours of Theme.qml that an accent stands on, and the text that stands on an accent.
const rgb = (hex) => [1, 3, 5].map((at) => parseInt(hex.slice(at, at + 2), 16) / 255);
const theme = require('node:fs').readFileSync(require('node:path').join(__dirname, '../contents/ui/theme/Theme.qml'), 'utf8');
const themed = (name) => rgb(theme.match(new RegExp(`property color ${name}: (?:Qt\\.alpha\\()?"(#[0-9a-f]{6})"`))[1]);
const hsl = (h, s, l) => [0, 8, 4].map((n) => { const k = (n + h / 30) % 12; return l - s * Math.min(l, 1 - l) * Math.max(-1, Math.min(k - 3, 9 - k, 1)); });

test('every accent can be read on the island, and dark text on it', () => {
    const surfaces = ['island', 'tile', 'raised'].map(themed);
    const ink = themed('ink');
    for (let h = 0; h < 360; h += 15) {
        for (const s of [0, 0.3, 0.7, 1]) {
            for (const l of [0, 0.1, 0.25, 0.4, 0.5, 0.7, 0.9, 1]) {
                const { r, g, b } = readable(...hsl(h, s, l));
                const light = luminance(r, g, b);
                for (const surface of [...surfaces, ink])
                    assert.ok(contrast(light, luminance(...surface)) >= 4.5, `hsl ${h} ${s} ${l} on ${surface}`);
            }
        }
    }
});

test("a colour that is bright enough stays as it is, the island's own above all", () => {
    for (const color of ['#26b8ff', '#63e6be', '#ff6b5e', '#ffffff']) {
        const { r, g, b } = readable(...rgb(color));
        rgb(color).forEach((part, i) => assert.ok(Math.abs(part - [r, g, b][i]) < 1e-9, color));
    }
});

test('yellow and red are signals, other colours and greys are not', () => {
    for (const color of ['sand', 'coral'])
        assert.ok(isSignal(...themed(color)), color);
    for (const color of ['#ff0000', '#ff8800', '#ffd000'])
        assert.ok(isSignal(...rgb(color)), color);
    for (const color of ['#26b8ff', '#63e6be', '#3daee9', '#9b59b6', '#e93a9a', '#e080a0', '#808080', '#ffffff', '#00ff00'])
        assert.ok(!isSignal(...rgb(color)), color);
});

test('the desktop\'s colour is read as KDE writes it', () => {
    const read = (text) => { const c = parse(text); return c && [c.r, c.g, c.b].map((part) => Math.round(part * 255)); };
    assert.deepEqual(read('61,174,233\n'), [61, 174, 233]);
    assert.deepEqual(read('61,174,233,255'), [61, 174, 233]);
    assert.deepEqual(read('#3daee9'), [61, 174, 233]);
    assert.deepEqual(read('#ff3daee9'), [61, 174, 233]);
    for (const text of ['', '\n', 'blue', '1,2', '300,0,0', ',,', undefined])
        assert.equal(parse(text), null, String(text));
});
