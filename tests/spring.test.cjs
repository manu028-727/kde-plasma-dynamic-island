const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const spring = load('island/Spring.js');

// Runs until it rests and reports the time and the largest value on the way.
const run = (from, to, { swing = 0.38, damping = 0.8, step = 1 / 60, v = 0 } = {}) => {
    let state = { x: from, v };
    let peak = from;
    let time = 0;
    while (!spring.atRest(state, to) && time < 5) {
        state = spring.advance(state, to, step, swing, damping);
        peak = to > from ? Math.max(peak, state.x) : Math.min(peak, state.x);
        time += step;
    }
    return { time, peak, x: state.x };
};

test('it arrives and swings past by as much as asked for', () => {
    const damping = spring.dampingFor(200, 0.025, 5);
    const { time, peak } = run(0, 200, { damping, step: 1 / 1000 });
    assert.ok(Math.abs(peak - 205) < 0.2, `peak ${peak}`);
    assert.ok(time < 0.7, `took ${time} s`);
});

test('a long way does not swing past by more than the limit', () => {
    for (const distance of [10, 100, 500, -500, 1500]) {
        const { peak } = run(0, distance, { damping: spring.dampingFor(distance, 0.025, 5), step: 1 / 1000 });
        assert.ok(Math.abs(peak - distance) <= 5.1, `${distance}: ${peak}`);
    }
});

test('without overshoot it never passes the target', () => {
    const { peak } = run(500, 36, { damping: 1, step: 1 / 240 });
    assert.ok(peak >= 36 - 1e-6);
    assert.equal(spring.dampingFor(100, 0, 5), 1);
});

test('the frame rate makes no difference', () => {
    const at = (step) => {
        let state = { x: 0, v: 0 };
        for (let i = 0; i < Math.round(0.2 / step); ++i)
            state = spring.advance(state, 100, step, 0.38, 0.8);
        return state.x;
    };
    assert.ok(Math.abs(at(1 / 1000) - at(1 / 20)) < 1e-6);
});

test('turning around keeps the speed', () => {
    let state = { x: 0, v: 0 };
    for (let i = 0; i < 5; ++i)
        state = spring.advance(state, 300, 1 / 60, 0.38, 0.8);
    const next = spring.advance(state, 0, 1 / 1000, 0.3, 1);
    assert.ok(state.v > 100);
    assert.ok(next.x > state.x, 'still moving the old way for a moment');
});
