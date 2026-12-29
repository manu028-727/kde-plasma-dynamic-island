const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const { choose } = load('system/PlayerChoice.js');

const player = (objectName, playing = false) => ({ objectName, playing });
const pick = (players, last = null) => choose(players, last, (one) => one.playing);

test('nothing to choose from', () => {
    assert.equal(pick([]), null);
    assert.equal(pick([undefined, null]), null);
});

test('the player that plays is shown', () => {
    const paused = player('firefox');
    const playing = player('Plexamp', true);
    assert.equal(pick([paused, playing]), playing);
    assert.equal(pick([paused, playing], paused), playing);
});

test('a second player that starts does not take over', () => {
    const first = player('Plexamp', true);
    const second = player('firefox', true);
    assert.equal(pick([second, first], first), first);
});

test('the last player stays when nothing plays', () => {
    const first = player('firefox');
    const last = player('Plexamp');
    assert.equal(pick([first, last], last), last);
    assert.equal(pick([first, last]), first);
});

test('a player that quit is let go', () => {
    const gone = player('Plexamp', true);
    const left = player('firefox');
    assert.equal(pick([], gone), null);
    assert.equal(pick([left], gone), left);
});

test('playerctld is never shown', () => {
    const relay = player('playerctld', true);
    const real = player('Plexamp');
    assert.equal(pick([relay]), null);
    assert.equal(pick([relay], relay), null);
    assert.equal(pick([relay, real]), real);
});
