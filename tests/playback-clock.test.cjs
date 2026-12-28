const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const clocks = load('system/PlaybackClock.js');

const S = 1000000;
const seconds = (clock, now, length = 200) => clocks.at(clock, length * S, now * 1000) / S;
const start = (position, playing, now) => clocks.start(position * S, playing, now * 1000);
const report = (clock, position, now) => clocks.report(clock, position * S, now * 1000);
const play = (clock, playing, now) => clocks.play(clock, playing, now * 1000);

test('it follows a player that counts', () => {
    let clock = start(10, true, 100);
    for (let i = 1; i <= 5; ++i) {
        clock = report(clock, 10 + i * 0.99, 100 + i);
        assert.equal(seconds(clock, 100 + i), 10 + i * 0.99);
    }
});

test('it counts for a player that keeps repeating itself', () => {
    let clock = start(0, true, 0);
    for (let i = 1; i <= 30; ++i)
        clock = report(clock, 0, i);
    assert.equal(seconds(clock, 30), 30);
    assert.equal(seconds(clock, 500), 200, 'not past the end');
});

test('the next song starts at 0, whatever the player still says about the last one', () => {
    let clock = report(start(0, true, 0), 148, 148);
    clock = clocks.nextSong(clock, 199000);
    clock = report(clock, 148, 200);
    assert.equal(seconds(clock, 199), 0);
    assert.equal(seconds(clock, 219), 20);
    clock = report(clock, 21, 220);
    assert.equal(seconds(clock, 222), 23, 'and it still listens');
});

test('a pause holds it, and it goes on from there', () => {
    let clock = play(start(0, true, 0), false, 40);
    assert.equal(seconds(clock, 90), 40);
    clock = report(clock, 41, 90);
    assert.equal(seconds(clock, 95), 41, 'the player knows better');
    clock = report(play(clock, true, 100), 41, 100.1);
    assert.equal(seconds(clock, 110), 51);
});

test('a player that forgets its position after a pause does not send it back to the start', () => {
    let clock = play(report(play(start(0, true, 0), false, 40), 40, 40), true, 60);
    clock = report(clock, 0, 60.1);
    assert.equal(seconds(clock, 70), 50);
    clock = report(report(clock, 3, 71), 0, 80);
    assert.equal(seconds(clock, 80), 0, 'but going back to the start later on counts');
});

test('a jump and another speed are followed', () => {
    let clock = report(start(10, true, 0), 120, 5);
    assert.equal(seconds(clock, 6), 121);
    clock = clocks.setRate(clock, 1.5, 6000);
    assert.equal(seconds(clock, 16), 136);
    assert.equal(seconds(clocks.setRate(clock, 0, 16000), 17), 137, 'no speed is normal speed');
});

test('a repeated song starts again, unless the player stays at the end', () => {
    const length = 200 * S;
    const silent = start(0, true, 0);
    assert.equal(clocks.repeat(silent, length, 201000), silent, 'it may just be late');
    assert.equal(seconds(clocks.repeat(silent, length, 203000), 203), 3);
    const waiting = report(silent, 200, 200);
    assert.equal(clocks.repeat(waiting, length, 260000), waiting);
    assert.equal(clocks.repeat(silent, 0, 260000), silent, 'a radio has no end');
});
