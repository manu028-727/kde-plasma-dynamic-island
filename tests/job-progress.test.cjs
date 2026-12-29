const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const { overall } = load('system/JobProgress.js');
const job = (percentage, total = 0) => ({ percentage, total, processed: total * Math.max(0, percentage) / 100 });

test('one job has its own progress', () => {
    assert.equal(overall([], []), -1);
    assert.equal(overall([job(42)], []), 42);
    assert.equal(overall([job(42, 1000)], []), 42);
    assert.equal(overall([job(-1)], []), -1);
});

test('a large one weighs more than a small one', () => {
    assert.equal(overall([job(100, 100), job(0, 900)], []), 10);
    assert.equal(overall([job(100), job(0)], []), 50);
    // Not when the size of one of them is unknown.
    assert.equal(overall([job(100, 100), job(0)], []), 50);
});

test('it does not jump back when one is done', () => {
    const before = overall([job(99, 100), job(50, 100), job(20, 100)], []);
    const after = overall([job(50, 100), job(20, 100)], [100]);
    assert.ok(after >= before, `${before} ${after}`);
    assert.ok(overall([job(50), job(20)], [0]) >= overall([job(99), job(50), job(20)], []));
});

test('a cancelled one is left out', () => {
    assert.equal(overall([job(50, 100), job(100, 100)], []), 75);
    assert.equal(overall([job(-1), job(60)], []), 60);
});
