const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const rules = load('system/NotificationRules.js');
const SUMMARY = 'summary';

const note = (key, more = {}) => ({ key, app: '', service: '', name: 'App', critical: false, low: false, brief: false, duringQuiet: false, time: 0, ...more });
const nobody = { apps: [], services: [] };
// Plasma's own defaults.
const settings = (more = {}) => ({ popupsOff: nobody, historyOff: nobody, quietOff: nobody, lowPopups: true, lowHistory: false, criticalInQuiet: true, ...more });

test('what may open the island', () => {
    assert.equal(rules.mayOpen(note('a'), settings(), false), true);
    assert.equal(rules.mayOpen(note('a', { low: true }), settings(), false), true);
    assert.equal(rules.mayOpen(note('a', { low: true }), settings({ lowPopups: false }), false), false);
});

test('"Do not disturb" lets critical ones and chosen applications through', () => {
    assert.equal(rules.mayOpen(note('a'), settings(), true), false);
    assert.equal(rules.mayOpen(note('a', { critical: true }), settings(), true), true);
    assert.equal(rules.mayOpen(note('a', { critical: true }), settings({ criticalInQuiet: false }), true), false);
    const mia = settings({ quietOff: { apps: ['chat'], services: ['phone'] } });
    assert.equal(rules.mayOpen(note('a', { app: 'chat' }), mia, true), true);
    assert.equal(rules.mayOpen(note('a', { service: 'phone' }), mia, true), true);
    assert.equal(rules.mayOpen(note('a', { app: 'mail' }), mia, true), false);
});

test('an application can be kept from opening it, critical or not', () => {
    const off = settings({ popupsOff: { apps: ['noisy'], services: [] }, quietOff: { apps: ['noisy'], services: [] } });
    for (const quiet of [false, true]) {
        assert.equal(rules.mayOpen(note('a', { app: 'noisy' }), off, quiet), false);
        assert.equal(rules.mayOpen(note('a', { app: 'noisy', critical: true }), off, quiet), false);
    }
    // One without a name is nobody in particular.
    assert.equal(rules.mayOpen(note('a'), settings({ popupsOff: { apps: [''], services: [''] } }), false), true);
});

test('what stays in the list', () => {
    assert.equal(rules.isKept(note('a'), settings()), true);
    assert.equal(rules.isKept(note('a', { brief: true }), settings()), false);
    assert.equal(rules.isKept(note('a', { low: true }), settings()), false);
    assert.equal(rules.isKept(note('a', { low: true }), settings({ lowHistory: true })), true);
    const off = settings({ historyOff: { apps: ['noisy'], services: [] } });
    assert.equal(rules.isKept(note('a', { app: 'noisy' }), off), false);
    assert.equal(rules.isKept(note('a', { app: 'noisy', duringQuiet: true }), off), true);
});

test('how long it is shown', () => {
    assert.equal(rules.duration(-1, 4000), 4000);
    assert.equal(rules.duration(3000, 4000), 3000);
    assert.equal(rules.duration(0, 4000), 8000);
    assert.equal(rules.duration(100, 4000), 2000);
    assert.equal(rules.duration(3600000, 4000), 30000);
});

// Lets them arrive one after the other and returns who is shown, in that order.
function play(names, state = rules.none()) {
    const isCritical = (key) => key.startsWith('!');
    let turns = state;
    names.forEach((name, i) => {
        turns = rules.arrive(turns, name, isCritical(name), isCritical);
        if (i === 0 && turns.now === '')
            turns = rules.next(turns);
    });
    const shown = [];
    while (turns.now !== '') {
        shown.push(turns.now === SUMMARY ? turns.summed.length : turns.now);
        turns = rules.next(turns);
    }
    assert.equal(rules.isOver(turns), true);
    return shown;
}

test('a few take turns, many are summed up', () => {
    assert.deepEqual(play(['a']), ['a']);
    assert.deepEqual(play(['a', 'b', 'c']), ['a', 'b', 'c']);
    assert.deepEqual(play(['a', 'b', 'c', 'd']), ['a', 3]);
    assert.deepEqual(play(['a', 'b', 'c', 'd', 'e', 'f']), ['a', 5]);
});

test('a critical one is next, and is never summed up', () => {
    assert.deepEqual(play(['a', 'b', '!x', 'c']), ['a', '!x', 'b', 'c']);
    assert.deepEqual(play(['a', 'b', 'c', 'd', '!x', 'e']), ['a', '!x', 4]);
    assert.deepEqual(play(['a', '!x', 'b', '!y']), ['a', '!x', '!y', 'b']);
});

test('nobody is shown twice for one arrival', () => {
    assert.deepEqual(play(['a', 'b', 'b', 'a']), ['a', 'b']);
});

test('more arrive while they are being summed up', () => {
    let turns = { now: SUMMARY, waiting: [], summed: ['a', 'b'] };
    turns = rules.arrive(turns, 'c', false, () => false);
    assert.deepEqual(plain(turns), { now: SUMMARY, waiting: [], summed: ['a', 'b', 'c'] });
    turns = rules.arrive(turns, '!x', true, (key) => key === '!x');
    turns = rules.next(turns);
    assert.equal(turns.now, '!x');
});

test('a critical one interrupts the summing up, which is not repeated', () => {
    let turns = { now: SUMMARY, waiting: ['!x'], summed: ['a', 'b'] };
    turns = rules.next(turns);
    assert.deepEqual(plain(turns), { now: '!x', waiting: [], summed: [] });
});

test('one that is taken back loses its turn', () => {
    const turns = { now: 'a', waiting: ['b', 'c'], summed: [] };
    assert.equal(rules.without(turns, () => true), turns);
    assert.deepEqual(plain(rules.without(turns, (key) => key !== 'a')), { now: '', waiting: ['b', 'c'], summed: [] });
    assert.deepEqual(plain(rules.without(turns, (key) => key !== 'b')), { now: 'a', waiting: ['c'], summed: [] });
    const summary = { now: SUMMARY, waiting: [], summed: ['a', 'b'] };
    assert.equal(rules.without(summary, (key) => key === 'a').now, SUMMARY);
    assert.equal(rules.without(summary, () => false).now, '');
});

test('a summary of one is just that one', () => {
    assert.equal(rules.next({ now: 'a', waiting: [], summed: ['b'] }).now, 'b');
});

test('groups by application, the newest first', () => {
    const all = [note('1', { app: 'mail', name: 'Mail' }), note('2', { app: 'chat', name: 'Chat' }), note('3', { app: 'mail', name: 'Mail' }), note('4', { service: 'phone', name: 'Phone' }), note('5', { name: 'script' })];
    const groups = plain(rules.groups(all, (one) => one.key === '4' || one.key === '2'));
    assert.deepEqual(groups.map((group) => [group.id, group.keys, group.fresh]), [['mail', ['1', '3'], 0], ['chat', ['2'], 1], ['phone', ['4'], 1], ['script', ['5'], 0]]);
    assert.deepEqual(plain(rules.namesOf(all)), ['Mail', 'Chat', 'Phone', 'script']);
});

test('the newest comes first, whatever the order of Plasma', () => {
    const all = [note('old', { time: 1 }), note('new', { time: 9 }), note('middle', { time: 5 })];
    assert.deepEqual(plain(rules.newestFirst(all)).map((one) => one.key), ['new', 'middle', 'old']);
    assert.deepEqual(all.map((one) => one.key), ['old', 'new', 'middle']);
    assert.deepEqual(plain(rules.newestFirst([note('a', { time: 3 }), note('b', { time: 3 })])).map((one) => one.key), ['a', 'b']);
});
