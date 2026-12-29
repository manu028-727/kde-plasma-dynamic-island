const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const { choose, pairOf } = load('activities/ActivityChoice.js');

// As in the providers.
const kinds = {
    level: { priority: 500, lasts: false, ringFit: 0 },
    alert: { priority: 450, lasts: false, ringFit: 0 },
    over: { priority: 420, lasts: true, ringFit: 0 },
    critical: { priority: 400, lasts: true, ringFit: 0 },
    timer: { priority: 320, lasts: true, ringFit: 2 },
    job: { priority: 300, lasts: true, ringFit: 1 },
    notice: { priority: 200, lasts: false, ringFit: 0 },
    media: { priority: 100, lasts: true, ringFit: 0 },
    idle: { priority: 0, lasts: false, ringFit: 0 }
};
const two = (names, more = {}) => {
    const all = Object.keys(kinds).map((key) => ({ key, active: key === 'idle' || names.includes(key), ...kinds[key] }));
    const { pill, bubble } = plain(choose(all, { enabled: true, allowed: () => true, hidden: '', swapped: '', ...more }));
    return [pill, bubble];
};

test('one thing has the pill to itself', () => {
    assert.deepEqual(two([]), ['idle', '']);
    for (const key of ['media', 'timer', 'job', 'critical', 'level', 'notice'])
        assert.deepEqual(two([key]), [key, '']);
});

test('what has a text goes into the pill, what a ring can show into the bubble', () => {
    assert.deepEqual(two(['media', 'timer']), ['media', 'timer']);
    assert.deepEqual(two(['media', 'job']), ['media', 'job']);
    assert.deepEqual(two(['job', 'timer']), ['job', 'timer']);
    assert.deepEqual(two(['critical', 'media']), ['critical', 'media']);
    assert.deepEqual(two(['critical', 'timer']), ['critical', 'timer']);
    // It wants to be read now.
    assert.deepEqual(two(['over', 'media']), ['over', 'media']);
});

test('a third thing waits', () => {
    assert.deepEqual(two(['media', 'job', 'timer']), ['job', 'timer']);
    assert.deepEqual(two(['media', 'job', 'timer', 'critical']), ['critical', 'timer']);
});

test('something short takes the pill, and the bubble stays as it is', () => {
    assert.deepEqual(two(['level', 'media', 'timer']), ['level', 'timer']);
    assert.deepEqual(two(['alert', 'job', 'timer']), ['alert', 'timer']);
    assert.deepEqual(two(['level', 'media']), ['level', '']);
    // A message opens the island, but isn't in the pill then either.
    assert.deepEqual(two(['notice', 'media', 'timer']), ['media', 'timer']);
});

test('turned around by the user', () => {
    const swapped = pairOf('timer', 'media');
    assert.equal(swapped, pairOf('media', 'timer'));
    assert.deepEqual(two(['media', 'timer'], { swapped }), ['timer', 'media']);
    // Not for another pair.
    assert.deepEqual(two(['job', 'timer'], { swapped }), ['job', 'timer']);
});

test('pushed aside', () => {
    assert.deepEqual(two(['media', 'timer'], { hidden: 'timer' }), ['media', '']);
    assert.deepEqual(two(['media', 'job', 'timer'], { hidden: 'timer' }), ['media', 'job']);
    // There is nothing else to show.
    assert.deepEqual(two(['timer'], { hidden: 'timer' }), ['timer', '']);
    assert.deepEqual(two(['level', 'media', 'timer'], { hidden: 'timer' }), ['level', '']);
});

test('what may be in the bubble', () => {
    const allowed = (key) => key !== 'timer';
    assert.deepEqual(two(['media', 'timer'], { allowed }), ['timer', 'media']);
    assert.deepEqual(two(['media', 'timer'], { allowed: () => false }), ['timer', '']);
    // Turning it around doesn't get past that.
    assert.deepEqual(two(['media', 'timer'], { allowed, swapped: pairOf('media', 'timer') }), ['timer', 'media']);
});

test('switched off, it is as it was before', () => {
    assert.deepEqual(two(['media', 'timer'], { enabled: false }), ['timer', '']);
    assert.deepEqual(two(['media', 'job'], { enabled: false }), ['job', '']);
});
