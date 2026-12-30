const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const layout = load('controlcenter/LayoutMath.js');
const tile = (id, w, h, col, row) => ({ id, w, h, v: 2, ...(col === undefined ? {} : { col, row }) });

const assertNoOverlap = (tiles) => {
    const taken = new Set();
    for (const [id, t] of Object.entries(tiles)) {
        assert.ok(t.col >= 0 && t.row >= 0 && t.col + t.w <= 8, `${id} is outside the grid`);
        for (let y = t.row; y < t.row + t.h; ++y) {
            for (let x = t.col; x < t.col + t.w; ++x) {
                assert.ok(!taken.has(`${x},${y}`), `${id} overlaps at ${x},${y}`);
                taken.add(`${x},${y}`);
            }
        }
    }
};

test('a layout saved by an earlier version still loads as it was', () => {
    // As written by 0.3.x after an edit.
    const saved = '[{"id":"volume","w":1,"h":4,"v":2,"col":6,"row":0},{"id":"media","w":6,"h":3,"v":2,"col":0,"row":2}]';
    assert.deepEqual(plain(layout.parse(saved)), JSON.parse(saved));
});

test('the oldest layouts, with cells twice as large and no positions, are converted', () => {
    assert.deepEqual(plain(layout.parse('[{"id":"wifi","w":1,"h":1},{"id":"notifications","w":4,"h":3}]')),
        [tile('wifi', 2, 2), tile('notifications', 8, 6)]);
});

test('unusable layouts fall back to the default one', () => {
    const standard = plain(layout.parse(''));
    assert.equal(standard.length, 12);
    assertNoOverlap(plain(layout.pack(standard).tiles));
    for (const text of ['[]', '{}', '7', 'null', '[{"id":"gone"}]', '[null]'])
        assert.deepEqual(plain(layout.parse(text)), standard, text);

    const quiet = load('controlcenter/LayoutMath.js', { console: { warn() {} } });
    assert.deepEqual(plain(quiet.parse('[{"id":')), standard);
});

test('unknown, repeated and impossible tiles are repaired', () => {
    const result = plain(layout.sanitize([
        tile('wifi', 99, -3, 7, 1e9), tile('wifi', 2, 2, 0, 0), { id: 'nope' }, tile('userPower', 6, 6, -4, 0), { id: 'theme', w: 'x', h: null, v: 2, col: 1 }
    ]));
    assert.deepEqual(result, [tile('wifi', 8, 1, 0, 63), tile('userPower', 6, 3, 0, 0), tile('theme', 1, 1)]);
});

test('tiles without a free cell move to the next one and never overlap', () => {
    const packed = plain(layout.pack([tile('a', 4, 2, 0, 0), tile('b', 4, 2, 2, 0), tile('c', 8, 1), tile('d', 1, 1)]));
    assert.deepEqual(packed.tiles.b, { col: 4, row: 0, w: 4, h: 2 });
    assert.deepEqual(packed.tiles.c, { col: 0, row: 2, w: 8, h: 1 });
    assert.equal(packed.rows, 4);
    assertNoOverlap(packed.tiles);
});

test('a dropped tile gets its cell and what was there makes room', () => {
    const before = [tile('wifi', 4, 2, 0, 0), tile('theme', 4, 2, 4, 0), tile('settings', 2, 2, 0, 2)];
    const after = plain(layout.settle(layout.insertAt(before, tile('media', 4, 2), 2, 0)));
    const places = Object.fromEntries(after.map((t) => [t.id, t]));
    assert.deepEqual([places.media.col, places.media.row], [2, 0]);
    assertNoOverlap(places);
    assert.deepEqual(before.map((t) => t.id), ['wifi', 'theme', 'settings'], 'the given layout is unchanged');
});

test('a resized tile keeps its corner and its limits', () => {
    const before = [tile('wifi', 2, 2, 0, 0), tile('userPower', 2, 2, 2, 0)];
    const after = plain(layout.settle(layout.resize(before, 1, 6, 9)));
    assert.deepEqual(after[0], tile('userPower', 6, 3, 2, 0));
    assertNoOverlap(Object.fromEntries(after.map((t) => [t.id, t])));
    assert.equal(before[1].w, 2, 'the given layout is unchanged');
});

test('settling a settled layout changes nothing', () => {
    const once = plain(layout.settle(layout.parse('')));
    assert.deepEqual(plain(layout.settle(once)), once);
    assert.ok(layout.same(once, layout.parse(JSON.stringify(once))));
});

test('the tiles are read line by line, whatever order they were saved in', () => {
    const saved = [tile('theme', 3, 2, 4, 2), tile('media', 6, 2, 0, 0), tile('volume', 1, 4, 7, 0), tile('wifi', 4, 2, 0, 2)];
    assert.deepEqual(plain(layout.inReadingOrder(saved)).map((t) => [t.id, t.index]), [['media', 1], ['volume', 2], ['wifi', 3], ['theme', 0]]);
});

test('with the keyboard a tile moves one cell at a time, past the others', () => {
    let tiles = [tile('wifi', 2, 2, 0, 0), tile('theme', 2, 2, 2, 0)];
    const move = (cols, rows) => {
        const index = tiles.findIndex((t) => t.id === 'wifi');
        tiles = plain(layout.settle(layout.moveBy(tiles, index, cols, rows)));
        const places = Object.fromEntries(tiles.map((t) => [t.id, t]));
        assertNoOverlap(places);
        return [places.wifi.col, places.wifi.row];
    };
    assert.deepEqual(move(-1, 0), [0, 0], 'it stays at the edge');
    assert.deepEqual(move(1, 0), [1, 0]);
    assert.deepEqual(move(1, 0), [2, 0]);
    assert.deepEqual(move(0, 1), [2, 1]);
    for (let i = 0; i < 9; ++i)
        move(1, 0);
    assert.deepEqual(move(1, 0), [6, 1], 'and at the other one');
});

test('the default layout fits on a screen without scrolling, and leaves no holes', () => {
    const tiles = plain(layout.parse(''));
    const packed = plain(layout.pack(tiles));
    // Eleven rows are 634 pixels: 80 % of a screen with 800, or 59 % of one with 1080.
    assert.equal(packed.rows, 11);
    assert.equal(tiles.reduce((cells, tile) => cells + tile.w * tile.h, 0), 8 * packed.rows);
    for (const tile of tiles)
        assert.deepEqual([packed.tiles[tile.id].col, packed.tiles[tile.id].row], [tile.col, tile.row], tile.id);
    // Without Plasma's own widget, these are nowhere else.
    for (const id of ['notifications', 'volume', 'media', 'wifiDevices', 'userPower'])
        assert.ok(tiles.some((tile) => tile.id === id), id);
});

test('a saved default of an earlier version is the default, and nothing else is', () => {
    const standard = plain(layout.parse(''));
    const cells = 'appVolumes:4,3,4,10 appearanceMode:2,2,6,8 bluetoothDiscovery:4,3,4,5 brightness:1,4,7,0 doNotDisturb:2,2,4,8 focusTimer:2,2,0,8 kdeConnect:8,4,0,13 media:6,3,0,2 notifications:8,6,0,17 plainTimer:2,2,2,8 settings:2,1,6,4 soundOutput:4,3,0,10 userPower:6,2,0,0 volume:1,4,6,0 wifiDevices:4,3,0,5';
    // As 0.7.2 to 0.9.0 saved it, in any order.
    const former = cells.split(' ').reverse().map((one) => { const [id, size] = one.split(':'); const [w, h, col, row] = size.split(',').map(Number); return tile(id, w, h, col, row); });
    assert.deepEqual(plain(layout.parse(JSON.stringify(former))), standard);
    // One that somebody has changed, however little, is theirs.
    const own = former.map((one) => one.id === 'settings' ? { ...one, h: 2 } : one);
    assert.equal(plain(layout.parse(JSON.stringify(own))).length, 15);
    assert.equal(plain(layout.parse(JSON.stringify(former.slice(1)))).length, 14);
});
