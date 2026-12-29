const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const state = load('system/DeviceState.js');
const DAY = 86400000;

test('what was saved is read back, and nonsense is left out', () => {
    assert.deepEqual(plain(state.parse('')), {});
    assert.deepEqual(plain(state.parse('{broken')), {});
    assert.deepEqual(plain(state.parse('[1]')), {});
    assert.deepEqual(plain(state.parse('{"a":{"charge":62.4,"at":5},"b":{"charge":140,"at":5},"c":{"charge":3},"d":null}')), { a: { charge: 62, at: 5 } });
});

test('a device is remembered, and old ones are forgotten', () => {
    let known = state.remember({}, 'a', 62, 1000);
    known = state.remember(known, 'b', 80, 2000);
    known = state.remember(known, 'a', 61, 3000);
    assert.deepEqual(plain(known), { a: { charge: 61, at: 3000 }, b: { charge: 80, at: 2000 } });
    assert.deepEqual(Object.keys(state.remember(known, 'c', 5, 3000 + 7 * DAY)), ['c']);
    for (let i = 0; i < 40; ++i)
        known = state.remember(known, 'x' + i, 50, 4000 + i);
    assert.equal(Object.keys(known).length, 20);
    assert.ok(known.x39 && !known.a);
});

test('those that are there come first', () => {
    const device = (name, reachable, paired = true) => ({ name, reachable, paired });
    const names = state.sorted([device('Zebra', false), device('new one', true, false), device('Phone', true), device('Alpha', false), device('stranger', false, false)]).map((one) => one.name);
    assert.deepEqual(plain(names), ['Phone', 'new one', 'Alpha', 'Zebra', 'stranger']);
});

test('a battery counts with old and new versions of KDE Connect', () => {
    assert.equal(state.chargeOf({ charge: 82, hasBattery: true }), 82);
    assert.equal(state.chargeOf({ charge: 82 }), 82);
    assert.equal(state.chargeOf({ charge: 0, hasBattery: true }), 0);
    assert.equal(state.chargeOf({ charge: 0, hasBattery: false }), -1);
    assert.equal(state.chargeOf({ charge: -1 }), -1);
    assert.equal(state.chargeOf({}), -1);
    assert.equal(state.chargeOf(null), -1);
});
