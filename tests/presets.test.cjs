const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const presets = load('controlcenter/Presets.js', { console: { warn() {} } });
const one = (id, w, h, col, row) => ({ id, w, h, col, row, v: 2 });
const read = (text) => plain(presets.parse(text));

test('presets are read back as they were saved', () => {
    const own = [{ name: 'Evening', tiles: [one('media', 8, 3, 0, 0), one('volume', 8, 1, 0, 3)] }];
    assert.deepEqual(read(presets.serialize(own)), own);
    assert.equal(presets.serialize([]), '');
    assert.deepEqual(read(''), []);
});

test('damaged ones are left out, and never become something else', () => {
    for (const text of ['{', '7', 'null', '[]', '{"own":7}', '{"own":[null,7,{}]}', '{"own":[{"name":"x"}]}', '{"own":[{"name":"x","tiles":[]}]}', '{"own":[{"name":"","tiles":[{"id":"media","w":4,"h":4}]}]}',
        // Without a tile that is known, it would be the default.
        '{"own":[{"name":"x","tiles":[{"id":"gone","w":2,"h":2}]}]}'])
        assert.deepEqual(read(text), [], text);
    const some = read('{"own":[{"name":"x","tiles":[{"id":"gone","w":2,"h":2,"v":2},{"id":"media","w":99,"h":3,"v":2}]}]}');
    assert.deepEqual(some[0].tiles, [one('media', 8, 3, 0, 0)]);
});

test('names are tidy and told apart', () => {
    assert.equal(presets.cleaned('  a\n b '), 'a b');
    assert.equal(presets.cleaned('x'.repeat(99)).length, 40);
    assert.equal(presets.cleaned(undefined), '');
    assert.equal(presets.freeName('My layout', ['Essentials']), 'My layout');
    assert.equal(presets.freeName('My layout', ['my LAYOUT', 'My layout 2']), 'My layout 3');
});

test('two layouts are the same in any order, but not with another place', () => {
    const [a, b] = [one('media', 8, 3, 0, 0), one('volume', 8, 1, 0, 3)];
    assert.ok(presets.same([a, b], [b, a]));
    assert.ok(!presets.same([a, b], [a]));
    assert.ok(!presets.same([a, b], [a, { ...b, w: 4 }]));
});
