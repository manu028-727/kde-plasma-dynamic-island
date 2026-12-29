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

// Song "a" of 200 seconds, saved by a player that keeps saying the same position.
const restore = (clock, position, playing, now, song = 'a') => clocks.restore(clocks.save(clock, 'a'), song, position * S, playing, 200 * S, now * 1000);

test('it goes on after a restart, although the player keeps saying the same', () => {
    assert.equal(seconds(restore(start(0, true, 0), 0, true, 90), 95), 95);
    const resumed = report(play(play(start(0, true, 0), false, 40), true, 60), 40, 60);
    assert.equal(seconds(restore(resumed, 40, true, 70), 75), 55);
    const paused = report(play(start(0, true, 0), false, 40), 40, 40);
    assert.equal(seconds(restore(paused, 40, false, 5000), 5005), 40);
});

test('after a restart, a player that says something new is right', () => {
    assert.equal(seconds(restore(start(0, true, 0), 120, true, 90), 95), 125);
    assert.equal(seconds(restore(start(0, true, 0), 60, false, 90), 95), 60, 'paused in the meantime');
});

test('what was saved is forgotten when it no longer fits', () => {
    const clock = start(0, true, 100);
    assert.equal(restore(clock, 0, true, 110, 'b'), null, 'another song');
    assert.equal(restore(clock, 0, true, 301), null, 'the song must be over');
    assert.equal(restore(clock, 0, true, 90), null, 'saved in the future');
    for (const text of ['', 'null', '{', '{"song":"a"}', '[]'])
        assert.equal(clocks.restore(text, 'a', 0, true, 200 * S, 0), null, text);
});

test('a jump counts from there, and the old position again is no news', () => {
    const before = start(0, true, 0);
    const jumped = clocks.jump(before, 150 * S, 10000);
    assert.equal(seconds(jumped, 12), 152);
    assert.equal(seconds(report(jumped, 0, 12), 13), 153, 'it keeps saying 0');
    assert.equal(seconds(report(jumped, 149, 12), 13), 150, 'the player knows better');
    assert.equal(seconds(before, 13), 13, 'and if it ignored the jump, the old clock went on');
});
