const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const arrange = load('controlcenter/Arrange.js');
const layout = load('controlcenter/LayoutMath.js');
const registry = load('controlcenter/ModuleRegistry.js');

const tile = (id, w, h, col, row) => ({ id, w, h, v: 2, col, row });
const standard = plain(layout.settle(layout.parse('')));
const get = (tiles, id) => tiles.find((one) => one.id === id);
const at = (tiles, id) => { const one = get(tiles, id); return [one.col, one.row]; };
const drop = (tiles, id, x, y, last, way) => plain(arrange.drop(tiles, get(tiles, id), x, y, last, way));
const rows = (tiles) => Math.max(...tiles.map((one) => one.row + one.h));

// Nothing outside, nothing over each other, and no empty row.
const check = (tiles, before) => {
    const taken = new Set();
    const used = new Set();
    for (const one of tiles) {
        assert.ok(one.col >= 0 && one.row >= 0 && one.col + one.w <= 8, `${one.id} is outside`);
        for (let row = one.row; row < one.row + one.h; ++row) {
            used.add(row);
            for (let col = one.col; col < one.col + one.w; ++col) {
                assert.ok(!taken.has(`${col},${row}`), `${one.id} overlaps at ${col},${row}`);
                taken.add(`${col},${row}`);
            }
        }
    }
    assert.equal(used.size, rows(tiles), 'an empty row');
    if (before)
        assert.deepEqual(tiles.map((one) => one.id), before.map((one) => one.id), 'none is lost, and in the same order');
    // What is saved comes back as it is.
    assert.ok(layout.same(plain(layout.settle(tiles)), tiles) && layout.samePlaces(plain(layout.settle(tiles)), tiles));
};

test('two tiles of the same size change places, and nothing else moves', () => {
    const { tiles, how } = drop(standard, 'wifiDevices', 6, 4);
    assert.equal(how, 'swap');
    assert.deepEqual([at(tiles, 'wifiDevices'), at(tiles, 'doNotDisturb')], [[6, 4], [0, 4]]);
    for (const one of standard) {
        if (!['wifiDevices', 'doNotDisturb'].includes(one.id))
            assert.deepEqual(get(tiles, one.id), one);
    }
    check(tiles, standard);
});

test('a wide one changes places with all that are under it', () => {
    const { tiles } = drop(standard, 'media', 1, 8);
    assert.deepEqual([at(tiles, 'media'), at(tiles, 'kdeConnect'), at(tiles, 'plainTimer')], [[0, 10], [0, 2], [4, 2]]);
    check(tiles, standard);
    // A small one next to a wide one, in the same row.
    const row = drop(standard, 'settings', 0, 10).tiles;
    assert.deepEqual([at(row, 'settings'), at(row, 'plainTimer'), at(row, 'kdeConnect')], [[0, 10], [6, 10], [2, 10]]);
    check(row, standard);
});

test('it goes where it is held, also between two places', () => {
    assert.deepEqual(at(drop(standard, 'wifiDevices', 5.3, 4.2).tiles, 'wifiDevices'), [6, 4]);
    assert.deepEqual(at(drop(standard, 'wifiDevices', 0.8, 4).tiles, 'wifiDevices'), [0, 4]);
    assert.deepEqual(at(drop(standard, 'wifiDevices', 1.3, 4).tiles, 'wifiDevices'), [2, 4]);
    // Far outside is at the edge.
    assert.deepEqual(at(drop(standard, 'wifiDevices', 40, 4).tiles, 'wifiDevices'), [6, 4]);
    assert.equal(at(drop(standard, 'wifiDevices', 0, 99).tiles, 'wifiDevices')[1], 11);
});

test('on the way past others, nothing is pushed down', () => {
    let last;
    for (let x = 0; x <= 6; x += 0.05) {
        last = drop(standard, 'wifiDevices', x, 4.1, last);
        assert.notEqual(last.how, 'down', `at ${x}`);
        assert.equal(rows(last.tiles), rows(standard));
    }
});

test('at the edge between two places it stays with the one it had', () => {
    const last = drop(standard, 'wifiDevices', 2, 4);
    let changes = 0;
    let now = last;
    for (let i = 0; i < 40; ++i) {
        const next = drop(standard, 'wifiDevices', 1.02 + (i % 2) * 0.06, 4, now);
        changes += next.col !== now.col;
        now = next;
    }
    assert.ok(changes <= 1, `${changes}`);
});

test('without a place to change with, the others go aside or down', () => {
    const gap = [tile('wifiDevices', 2, 2, 0, 0), tile('theme', 2, 2, 2, 0), tile('settings', 8, 1, 0, 2)];
    const beside = plain(arrange.drop(gap, tile('powerMode', 2, 2), 0, 0));
    assert.deepEqual([beside.how, at(beside.tiles, 'powerMode'), at(beside.tiles, 'wifiDevices'), at(beside.tiles, 'theme')], ['aside', [0, 0], [2, 0], [4, 0]]);
    check(beside.tiles);
    const down = drop(standard, 'settings', 0, 4);
    assert.deepEqual([down.how, at(down.tiles, 'settings'), at(down.tiles, 'wifiDevices'), at(down.tiles, 'bluetoothDiscovery')], ['down', [0, 4], [0, 5], [2, 4]]);
    check(down.tiles, standard);
});

test('one that passes others in a straight line has them close up behind it', () => {
    const { tiles, how } = drop(standard, 'doNotDisturb', 6, 0);
    assert.deepEqual([how, at(tiles, 'doNotDisturb'), at(tiles, 'volume'), at(tiles, 'brightness')], ['slide', [6, 0], [6, 2], [7, 2]]);
    assert.equal(rows(tiles), rows(standard));
    check(tiles, standard);
});

// Tiles as wide as the page: one is taller than the other, and there is something between them.
test('a large one passes the next one after a short way', () => {
    const list = [tile('media', 8, 3, 0, 0), tile('theme', 4, 1, 0, 3), tile('settings', 4, 1, 4, 3), tile('notifications', 8, 6, 0, 4), tile('kdeConnect', 8, 4, 0, 10)];
    const order = (tiles) => [...tiles].sort((a, b) => a.row - b.row || a.col - b.col).map((one) => one.id).join(' ');
    const ways = [
        ['kdeConnect', -1, 'media theme settings kdeConnect notifications'],
        ['notifications', 1, 'media theme settings kdeConnect notifications'],
        ['notifications', -1, 'media notifications theme settings kdeConnect'],
        ['media', 1, 'theme settings media notifications kdeConnect']
    ];
    for (const [id, way, expected] of ways) {
        const { row } = get(list, id);
        assert.equal(order(drop(list, id, 0, row + way * 0.3, null, way).tiles), order(list), `${id} has hardly moved`);
        const passed = drop(list, id, 0, row + way, null, way);
        assert.deepEqual([passed.how, order(passed.tiles)], ['slide', expected], id);
        check(passed.tiles, list);
        // And back again, when it comes back.
        assert.equal(order(drop(list, id, 0, row + way * 0.4, passed, -way).tiles), order(list), `${id} comes back`);
    }
    // To the other end of the page, everything else stays in its order.
    const first = drop(list, 'kdeConnect', 0, 0.2, null, -1).tiles;
    assert.equal(order(first), 'kdeConnect media theme settings notifications');
    check(first, list);
});

test('an empty row closes, and a gap stays', () => {
    const without = plain(arrange.remove(standard, 'notifications'));
    assert.equal(rows(without), 7);
    const gap = plain(arrange.remove(standard, 'media'));
    assert.deepEqual([rows(gap), at(gap, 'wifiDevices')], [11, [0, 4]]);
    check(gap);
    // The last one can't go.
    assert.equal(plain(arrange.remove([tile('wifiDevices', 2, 2, 0, 0)], 'wifiDevices')).length, 1);
});

test('a new one goes into the first gap, or to the end', () => {
    const gap = plain(arrange.remove(standard, 'media'));
    assert.deepEqual(at(plain(arrange.add(gap, tile('theme', 2, 2))), 'theme'), [0, 2]);
    assert.deepEqual(at(plain(arrange.add(gap, tile('kdeConnect2', 8, 4))), 'kdeConnect2'), [0, 11]);
    check(plain(arrange.add(gap, tile('theme', 2, 2))));
});

test('one that grows moves its neighbours aside while there is room', () => {
    const before = [tile('wifiDevices', 2, 2, 0, 0), tile('theme', 2, 2, 2, 0), tile('settings', 2, 2, 4, 0), tile('media', 8, 2, 0, 2)];
    const grown = plain(arrange.resize(before, 'wifiDevices', { w: 4, h: 2 }));
    assert.deepEqual([at(grown, 'theme'), at(grown, 'settings'), at(grown, 'media')], [[4, 0], [6, 0], [0, 2]]);
    check(grown, before);
    // Then there is no room left. Whatever goes down begins at the left.
    const more = plain(arrange.resize(before, 'wifiDevices', { w: 6, h: 2 }));
    assert.deepEqual([get(more, 'wifiDevices').w, at(more, 'theme'), at(more, 'settings'), at(more, 'media')], [6, [0, 2], [2, 2], [0, 4]]);
    check(more, before);
});

test('at its left edge, it is held by the right one', () => {
    const grown = plain(arrange.resize(standard, 'doNotDisturb', { col: 4, w: 4, h: 2 }));
    assert.deepEqual(get(grown, 'doNotDisturb'), tile('doNotDisturb', 4, 2, 4, 4));
    check(grown, standard);
    const smaller = plain(arrange.resize(standard, 'doNotDisturb', { col: 7, w: 1, h: 2 }));
    assert.deepEqual(at(smaller, 'doNotDisturb'), [7, 4]);
    // And never past the edge of the grid, or below its smallest size.
    const most = plain(arrange.resize(standard, 'notifications', { col: 7, w: 1, h: 1 }));
    assert.deepEqual([get(most, 'notifications').w, get(most, 'notifications').h, get(most, 'notifications').col], [2, 2, 6]);
});

test('one in the last column can still get wider', () => {
    const wide = plain(arrange.resize(standard, 'settings', { w: 4, h: 1 }));
    assert.deepEqual([get(wide, 'settings').col, get(wide, 'settings').w], [4, 4]);
    check(wide, standard);
    // It grows to the left then, and pushes the others there while there is room.
    const right = [tile('theme', 2, 2, 3, 0), tile('settings', 2, 2, 6, 0), tile('media', 8, 2, 0, 2)];
    const grown = plain(arrange.resize(right, 'settings', { w: 4, h: 2 }));
    assert.deepEqual([at(grown, 'settings'), at(grown, 'theme'), at(grown, 'media')], [[4, 0], [2, 0], [0, 2]]);
});

test('with the arrow keys it changes places with the next one', () => {
    const right = plain(arrange.step(standard, 'wifiDevices', 1, 0));
    assert.deepEqual([at(right, 'wifiDevices'), at(right, 'bluetoothDiscovery')], [[2, 4], [0, 4]]);
    assert.ok(layout.samePlaces(plain(arrange.step(right, 'wifiDevices', -1, 0)), standard), 'and back');
    assert.ok(layout.samePlaces(plain(arrange.step(standard, 'doNotDisturb', 1, 0)), standard), 'there is nothing further right');
    assert.ok(layout.samePlaces(plain(arrange.step(standard, 'userPower', 0, -1)), standard), 'nor above');
    const up = plain(arrange.step(standard, 'notifications', 0, -1));
    assert.equal(at(up, 'notifications')[1], 4);
    check(up, standard);
});

// The same numbers every time.
const random = (seed) => () => {
    seed = (seed * 1103515245 + 12345) % 2147483648;
    return seed / 2147483648;
};

test('thousands of random changes never break anything', () => {
    const ids = plain(registry.allModules()).map((module) => module.id);
    for (let seed = 1; seed <= 12; ++seed) {
        const next = random(seed * 7919);
        const upTo = (count) => Math.floor(next() * count);
        let tiles = plain(layout.settle(plain(registry.shippedLayouts())[seed % 3]));
        for (let i = 0; i < 250; ++i) {
            const before = JSON.stringify(tiles);
            const one = tiles[upTo(tiles.length)];
            const kind = upTo(10);
            let after;
            if (kind < 5) {
                const x = next() * 9 - 1;
                const y = next() * (rows(tiles) + 2) - 1;
                const result = plain(arrange.drop(tiles, one, x, y));
                // Held over the middle of a tall one, it goes above or below that.
                after = result.tiles;
                assert.ok(Math.hypot(result.col - Math.max(0, Math.min(8 - one.w, x)), result.row - Math.max(0, Math.min(rows(after) - one.h, y))) < 4.5, `far from where it is held: ${x}, ${y}`);
                assert.deepEqual([get(after, one.id).w, get(after, one.id).h], [one.w, one.h]);
            } else if (kind < 8) {
                const wanted = { w: 1 + upTo(8), h: 1 + upTo(6), ...(upTo(2) ? { col: upTo(8) } : {}) };
                after = plain(arrange.resize(tiles, one.id, wanted));
                const size = plain(layout.clampSize(one.id, get(after, one.id).w, get(after, one.id).h));
                assert.deepEqual([get(after, one.id).w, get(after, one.id).h], [size.w, size.h]);
                // The others keep their size.
                assert.ok(after.every((other) => other.id === one.id || other.w === get(tiles, other.id).w && other.h === get(tiles, other.id).h));
            } else if (kind === 8) {
                const steps = [[1, 0], [-1, 0], [0, 1], [0, -1]][upTo(4)];
                after = plain(arrange.step(tiles, one.id, ...steps));
            } else {
                const missing = ids.filter((id) => !tiles.some((other) => other.id === id));
                after = tiles.length > 5 && upTo(2) || missing.length === 0 ? plain(arrange.remove(tiles, one.id)) : plain(arrange.add(tiles, plain(registry.defaultSize(missing[upTo(missing.length)]))));
                check(after);
                tiles = after;
                continue;
            }
            assert.equal(JSON.stringify(tiles), before, 'the given ones are unchanged');
            check(after, tiles);
            tiles = after;
        }
    }
});
