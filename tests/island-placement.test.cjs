const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const p = load('placement/IslandPlacement.js');

const GAP = 6;
const W = 169;
const H = 36;
const left = { name: 'DP-1', x: 0, y: 0, width: 1920, height: 1080 };
const right = { name: 'HDMI-1', x: 1920, y: 0, width: 2560, height: 1440 };
const inside = (rect, s) => rect.x >= s.x + GAP && rect.y >= s.y + GAP
    && rect.x + rect.width <= s.x + s.width - GAP && rect.y + rect.height <= s.y + s.height - GAP;

test('screens are read from Qt objects and unusable ones are skipped', () => {
    const list = [
        { name: 'DP-1', virtualX: 0, virtualY: 0, width: 1920, height: 1080 },
        { name: 'off', virtualX: 0, virtualY: 0, width: 0, height: 0 },
        { name: 'HDMI-1', virtualX: 1920, virtualY: -200, width: 1706.67, height: 960 }
    ];
    assert.deepEqual(plain(p.screensFrom(list)).map((s) => s.name), ['DP-1', 'HDMI-1']);
    assert.equal(p.screensFrom(list)[1].y, -200);
    assert.deepEqual(plain(p.screensFrom(undefined)), []);
});

test('corners and centre stay put when the resolution or the pill width changes', () => {
    const small = { ...left, width: 1280, height: 720 };
    for (const s of [left, small, right]) {
        for (const w of [90, W, 320]) {
            assert.deepEqual(plain(p.place({ x: 0, y: 0 }, s, w, H)), { x: s.x + GAP, y: s.y + GAP });
            assert.deepEqual(plain(p.place({ x: 1, y: 1 }, s, w, H)),
                { x: s.x + s.width - GAP - w, y: s.y + s.height - GAP - H });
            const centred = p.place({ x: 0.5, y: 0 }, s, w, H);
            assert.ok(Math.abs(centred.x + w / 2 - (s.x + s.width / 2)) <= 0.5);
        }
    }
});

test('a spot survives the trip through the configuration', () => {
    for (const s of [left, right]) {
        for (const [x, y] of [[s.x + 6, 6], [s.x + 333, 417], [s.x + 1000, 900]]) {
            const saved = p.remember(p.emptySaved(), s.name, p.spotFor(x, y, s, W, H));
            const back = p.resolve(p.parseSaved(p.serialize(saved)), [left, right], '');
            assert.equal(back.screen.name, s.name);
            assert.deepEqual(plain(p.place(back.spot, back.screen, W, H)), { x, y });
        }
    }
});

test('damaged saved positions are ignored', () => {
    for (const text of ['', null, undefined, 'nonsense', '[]', '{}', '{"spots":4}', '{"spots":{"DP-1":null}}',
        '{"spots":{"DP-1":{"x":"a","y":0}}}', '{"spots":{"DP-1":{"x":null,"y":null}}}'])
        assert.equal(p.resolve(p.parseSaved(text), [left], 'DP-1'), null, String(text));
    const odd = p.parseSaved('{"screen":"gone","spots":{"DP-1":{"x":7,"y":-3}}}');
    assert.equal(odd.screen, 'DP-1');
    assert.deepEqual(plain(odd.spots['DP-1']), { x: 1, y: 0 });
});

test('an unplugged screen falls back and is used again when it returns', () => {
    let saved = p.remember(p.emptySaved(), 'DP-1', { x: 0.25, y: 0.5 });
    saved = p.remember(saved, 'HDMI-1', { x: 1, y: 1 });
    assert.equal(p.resolve(saved, [left, right], 'DP-1').screen.name, 'HDMI-1');

    const away = p.resolve(saved, [left], 'DP-1');
    assert.equal(away.screen.name, 'DP-1');
    assert.equal(away.away, true);
    assert.deepEqual(plain(away.spot), { x: 0.25, y: 0.5 });

    assert.equal(p.resolve(saved, [left, right], 'DP-1').away, false);
    assert.equal(p.resolve(saved, [], 'DP-1'), null);

    // A screen it has never been on uses the same relative spot.
    const onlyRight = p.remember(p.emptySaved(), 'HDMI-1', { x: 1, y: 0 });
    assert.deepEqual(plain(p.resolve(onlyRight, [left], 'missing').spot), { x: 1, y: 0 });
});

test('dragging snaps to the centre and the top edge without jumping', () => {
    const centre = (1920 - W) / 2;
    assert.equal(p.follow(centre + 10, 500, W, H, [left]).x, Math.round(centre));
    assert.equal(p.follow(centre + 60, 500, W, H, [left]).x, Math.round(centre + 60));
    assert.equal(p.follow(300, 18, W, H, [left]).y, GAP);
    assert.equal(p.follow(300, 80, W, H, [left]).y, 80);

    let previous = null;
    for (let x = centre - 60; x <= centre + 60; ++x) {
        const at = p.follow(x, 500, W, H, [left]).x;
        if (previous !== null)
            assert.ok(at >= previous && at - previous <= 3, `${x}: ${previous} -> ${at}`);
        previous = at;
    }
});

test('a dragged pill stays on the desktop but may straddle two screens', () => {
    for (const [x, y] of [[-500, -500], [5000, -10], [-80, 3000], [9000, 9000]]) {
        const at = p.follow(x, y, W, H, [left]);
        assert.ok(inside({ x: at.x, y: at.y, width: W, height: H }, left));
    }
    assert.equal(p.follow(1920 - W / 2, 400, W, H, [left, right]).x, Math.round(1920 - W / 2));
    // Below the shorter left screen there is nothing to straddle.
    const corner = p.follow(1860, 1200, W, H, [left, right]);
    assert.ok(inside({ x: corner.x, y: corner.y, width: W, height: H }, corner.screen));
    assert.equal(p.follow(0, 0, W, H, []), null);
});

test('letting go leaves the pill fully on one screen', () => {
    const at = p.settle(1920 - 60, 400, W, H, [left, right]);
    assert.equal(at.screen.name, 'HDMI-1');
    assert.equal(at.x, 1920 + GAP);
    assert.equal(p.settle(Math.round((1920 - W) / 2), 6, W, H, [left]).spot.x, 0.5);
    assert.deepEqual(plain(p.settle(Math.round((1920 - W) / 2), 6, W, H, [left]).spot), { x: 0.5, y: 0 });
});

test('the open island stays on screen and always covers the pill', () => {
    for (const s of [left, right]) {
        for (const spot of [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [1, 0.45], [0, 1], [0.5, 1], [1, 1], [0.3, 0.7]]) {
            const at = p.place({ x: spot[0], y: spot[1] }, s, W, H);
            const pill = { x: at.x, y: at.y, width: W, height: H };
            for (const [w, h] of [[294, 104], [430, 540], [620, 570]]) {
                const open = p.over(pill, w, h, s);
                assert.ok(inside(open, s), `${s.name} ${spot} ${w}x${h}`);
                assert.ok(p.holds(open, pill), 'it opens around the pill');
            }
        }
    }
});

test('it grows down from the top half and up from the bottom half', () => {
    const top = p.over({ x: 800, y: 6, width: W, height: H }, 430, 540, left);
    assert.equal(top.y, 6);
    const bottom = p.over({ x: 800, y: 1038, width: W, height: H }, 430, 540, left);
    assert.equal(bottom.y + 540, 1038 + H);
    // On a second screen the halves belong to that screen, not to the whole desktop.
    const lower = { name: 'B', x: 0, y: 1080, width: 1920, height: 1080 };
    assert.equal(p.over({ x: 800, y: 1100, width: W, height: H }, 430, 540, lower).y, 1100);
});

test('an island larger than its screen is centred instead of pushed out on one side', () => {
    const tiny = { name: 'T', x: 100, y: 0, width: 400, height: 300 };
    const open = p.over({ x: 200, y: 6, width: W, height: H }, 430, 540, tiny);
    assert.equal(open.x + 215, 300);
    assert.equal(open.y + 270, 150);
});

test('only a full-screen window on top of the stack hides the island', () => {
    const film = { fullScreen: true, minimized: false, order: 3 };
    const editor = { fullScreen: false, minimized: false, order: 5 };
    assert.equal(p.fullScreenOnTop([film]), true);
    assert.equal(p.fullScreenOnTop([film, editor]), false);
    assert.equal(p.fullScreenOnTop([film, { ...editor, minimized: true }]), true);
    assert.equal(p.fullScreenOnTop([{ ...film, minimized: true }]), false);
    assert.equal(p.fullScreenOnTop([]), false);
});

test('the window for a movement only leaves room where an edge moves', () => {
    const pill = { x: 800, y: 6, width: 130, height: 36 };
    const open = { x: 685, y: 6, width: 360, height: 104 };
    // The upper edge stays, so nothing above it may swallow clicks.
    assert.deepEqual(plain(p.around(pill, open, 6)), { x: 679, y: 6, width: 372, height: 110 });
    assert.deepEqual(plain(p.around(open, open, 6)), open);
    // Shapes on their way have edges between pixels.
    assert.deepEqual(plain(p.around({ x: 10.4, y: 5.5, width: 20.2, height: 10 }, { x: 12, y: 6, width: 4, height: 4 }, 0)), { x: 10, y: 5, width: 21, height: 11 });
    assert.equal(p.holds(open, pill), true);
    assert.equal(p.holds(pill, open), false);
});

const SIZE = 36;
const BUBBLE_GAP = 7;

test('the bubble is on the preferred side if there is room', () => {
    const side = (x, preferred) => p.bubbleSide({ x, y: 6, width: W, height: H }, SIZE, BUBBLE_GAP, left, preferred);
    assert.equal(side(800, 'right'), 'right');
    assert.equal(side(800, 'left'), 'left');
    // At the edges only the other side is left.
    assert.equal(side(1914 - W, 'right'), 'left');
    assert.equal(side(1914 - W - 42, 'right'), 'left');
    assert.equal(side(1914 - W - 43, 'right'), 'right');
    assert.equal(side(6, 'left'), 'right');
    assert.equal(p.bubbleSide({ x: 6, y: 6, width: 1908, height: H }, SIZE, BUBBLE_GAP, left, 'right'), '');
});

test('the bubble sticks to the edge that does not move', () => {
    const open = { x: 700, y: 100, width: 360, height: 158 };
    assert.deepEqual(plain(p.bubblePlace(open, SIZE, BUBBLE_GAP, 'right', true, 1)), { x: 1067, y: 100, width: SIZE, height: SIZE });
    assert.deepEqual(plain(p.bubblePlace(open, SIZE, BUBBLE_GAP, 'left', false, 1)), { x: 657, y: 222, width: SIZE, height: SIZE });
    // Inside it before it comes out.
    assert.equal(p.bubblePlace(open, SIZE, BUBBLE_GAP, 'right', true, 0).x, 1024);
    assert.equal(p.bubblePlace(open, SIZE, BUBBLE_GAP, 'left', true, 0).x, 700);
});

test('what opens over the pill leaves room for the bubble', () => {
    const pill = p.place({ x: 1, y: 0 }, left, W, H);
    const rect = { ...pill, width: W, height: H };
    assert.equal(p.over(rect, 360, 100, left).x, 1914 - 360);
    assert.equal(p.over(rect, 360, 100, left, 'right', 43).x, 1914 - 43 - 360);
    const atLeft = { x: 6, y: 6, width: W, height: H };
    assert.equal(p.over(atLeft, 360, 100, left, 'left', 43).x, 49);
    // In the middle it makes no difference.
    const middle = { x: 900, y: 6, width: W, height: H };
    assert.equal(p.over(middle, 360, 100, left, 'right', 43).x, p.over(middle, 360, 100, left).x);
});

const { outline } = load('island/Split.js');

test('the pill and the bubble are one outline until the neck breaks', () => {
    const parts = (way) => outline(172, 36, way).split('M').length - 1;
    assert.equal(parts(0), 1);
    assert.equal(parts(20), 1);
    assert.equal(parts(39), 1);
    assert.equal(parts(43), 2);
    for (let way = 0; way <= 43; way += 0.5) {
        const path = outline(172, 36, way);
        assert.ok(!/NaN|Infinity/.test(path), `${way}: ${path}`);
        const numbers = path.match(/-?\d+\.\d+/g).map(Number);
        assert.ok(Math.max(...numbers) <= 172 + 43 && Math.min(...numbers) >= 0, `${way}: ${path}`);
    }
});

