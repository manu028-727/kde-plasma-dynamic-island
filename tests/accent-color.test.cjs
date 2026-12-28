const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const { pick } = load('system/AccentColor.js');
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
