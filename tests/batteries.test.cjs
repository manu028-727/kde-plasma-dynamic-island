const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const batteries = load('system/Batteries.js');
const glyphs = load('glyphs.js');
const one = (name, percent, charging = false) => ({ name, percent, charging });
const names = (list) => Array.from(list).map((battery) => battery.name);

test('batteries get a symbol by what the system calls them', () => {
    const expected = { Mouse: 'mouse', Keyboard: 'keyboard', Headset: 'headphones', Headphone: 'headphones', 'Gaming Input': 'gamepad', Phone: 'phone', Tablet: 'tablet', Camera: 'camera', Unknown: 'battery', '': 'battery' };
    for (const [type, glyph] of Object.entries(expected)) {
        assert.equal(batteries.glyphFor(type), glyph, type);
        assert.ok(glyphs.names().includes(glyph), glyph);
    }
    assert.equal(batteries.glyphFor(undefined), 'battery');
});

test('what several know of is there once, by its name', () => {
    const all = batteries.together(one('Computer', 80), [one('MX Master 3', 50)], [one('mx-master 3', 45), one('Earbuds', 70), one('No battery', -1)], [one('Phone', 30)]);
    assert.deepEqual(names(all), ['Computer', 'MX Master 3', 'Earbuds', 'Phone']);
    // Without a name, nobody can tell.
    assert.equal(batteries.together(null, [one('', 10)], [one('', 20)], []).length, 2);
    assert.equal(batteries.together(null, [], [], []).length, 0);
});

test('the one to worry about is the emptiest that is not charging', () => {
    assert.equal(batteries.lowest([one('a', 50), one('b', 20), one('c', 5, true)]).name, 'b');
    assert.equal(batteries.lowest([one('a', 50, true), one('c', 5, true)]).name, 'c');
    assert.equal(batteries.lowest([]), null);
});
