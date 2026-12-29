const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const { choose, after, isLocal, ofDevice, nameWithout } = load('system/PlayerChoice.js');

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

test('the one picked by hand stays, even while another one plays', () => {
    const picked = player('Plexamp');
    const playing = player('firefox', true);
    const choice = (players) => choose(players, playing, (one) => one.playing, picked);
    assert.equal(choice([playing, picked]), picked);
    assert.equal(choice([playing]), playing, 'until it quits');
});

test('switching goes round the players with something to show', () => {
    const [one, two, silent, relay] = [player('one', true), player('two', true), player('silent'), player('playerctld', true)];
    const next = (players, current) => after(players, current, (p) => p.playing);
    assert.equal(next([one, silent, relay, two], one), two);
    assert.equal(next([one, silent, relay, two], two), one);
    assert.equal(next([one, silent, relay], one), null, 'there is no other');
    assert.equal(next([silent, one], silent), one);
    assert.equal(next([], null), null);
});

const remote = (identity, more = {}) => ({ objectName: 'kdeconnect.mpris_' + identity.length, identity, ...more });
const on = (device, names, players) => plain(ofDevice(players, device, names, (one) => !!one.playing).map((one) => one.identity));

test('players of other devices are not on this computer', () => {
    assert.equal(isLocal(player('firefox')), true);
    assert.equal(isLocal(remote('Firefox - Laptop')), false);
    assert.equal(isLocal(player('playerctld')), false);
    assert.equal(isLocal(null), false);
});

test('each player belongs to its device', () => {
    const names = ['Phone', 'Old - Phone', 'Laptop'];
    const players = [remote('VLC - Phone'), remote('Music - Old - Phone'), remote('Firefox - Laptop'), player('Phone'), player('playerctld'), null];
    assert.deepEqual(on('Phone', names, players), ['VLC - Phone']);
    assert.deepEqual(on('Old - Phone', names, players), ['Music - Old - Phone']);
    assert.deepEqual(on('Tablet', names, players), []);
    // Its name isn't known yet, or nobody knows whose player it is.
    assert.deepEqual(on('', [...names, ''], [...players, remote('Kodi - Attic')]), []);
});

test('a player that comes twice is shown once', () => {
    const names = ['Laptop'];
    const bare = remote('Mozilla firefox - Laptop', { track: 'Sea of clouds - Video site' });
    const full = remote('Mozilla Firefox - Laptop', { track: 'Sea of clouds', artist: 'Ann', artUrl: 'file:///a.png', length: 5 });
    assert.deepEqual(on('Laptop', names, [bare, full]), ['Mozilla Firefox - Laptop']);
    assert.deepEqual(on('Laptop', names, [full, bare]), ['Mozilla Firefox - Laptop']);
    // It is the same video, so both are about to stop.
    assert.deepEqual(on('Laptop', names, [full, { ...bare, playing: true }]), ['Mozilla Firefox - Laptop']);
    // Two videos in one browser.
    assert.deepEqual(on('Laptop', names, [full, { ...bare, track: 'Rain', playing: true }]), ['Mozilla firefox - Laptop']);
    assert.deepEqual(on('Laptop', names, [{ ...bare, track: 'Rain' }, full]), ['Mozilla Firefox - Laptop']);
    assert.deepEqual(on('Laptop', names, [remote('Browser - Laptop', { track: 'Sea of clouds' }), full]), ['Mozilla Firefox - Laptop']);
    assert.deepEqual(on('Laptop', names, [remote('VLC - Laptop', { track: 'Rain' }), full]).sort(), ['Mozilla Firefox - Laptop', 'VLC - Laptop']);
    assert.deepEqual(on('Laptop', names, [remote('VLC - Laptop'), full]).sort(), ['Mozilla Firefox - Laptop', 'VLC - Laptop']);
});

test('the name of the device is left out where it is clear', () => {
    assert.equal(nameWithout('Laptop', 'VLC - Laptop'), 'VLC');
    assert.equal(nameWithout('', 'VLC - Laptop'), 'VLC - Laptop');
    assert.equal(nameWithout('Phone', 'VLC - Laptop'), 'VLC - Laptop');
});
