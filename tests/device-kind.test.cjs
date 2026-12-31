const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const kind = load('system/DeviceKind.js');
const glyphs = load('glyphs.js');

test('Bluetooth devices get a symbol by the name of their icon', () => {
    const expected = {
        'audio-headset': 'headphones', 'audio-headphones': 'headphones', 'audio-card': 'speaker', 'input-keyboard': 'keyboard', 'input-mouse': 'mouse',
        'input-gaming': 'gamepad', 'input-tablet': 'tablet', 'phone': 'phone', 'computer': 'laptop', 'camera-photo': 'camera', 'preferences-system-bluetooth': 'bluetooth', '': 'bluetooth'
    };
    for (const [icon, glyph] of Object.entries(expected)) {
        assert.equal(kind.glyphFor(icon), glyph, icon);
        assert.ok(glyphs.names().includes(glyph), glyph);
    }
    assert.equal(kind.glyphFor(undefined), 'bluetooth');
});

test('sound outputs too', () => {
    assert.equal(kind.outputGlyph({ name: 'alsa_output.pci-0000_00.analog-stereo', formFactor: 'internal' }), 'speaker');
    assert.equal(kind.outputGlyph({ name: 'alsa_output.pci-0000_01.hdmi-stereo', formFactor: '' }), 'display');
    assert.equal(kind.outputGlyph({ name: 'bluez_output.00_11', formFactor: 'headset' }), 'headphones');
    assert.equal(kind.outputGlyph({ name: 'bluez_output.00_11' }), 'headphones');
    assert.equal(kind.outputGlyph({ name: 'bluez_output.00_11', formFactor: 'speaker' }), 'speaker');
    assert.equal(kind.outputGlyph(null), 'speaker');
});

test('devices that are found stay in their order, and new ones only come during a search', () => {
    const plain = (rows) => JSON.parse(JSON.stringify(rows));
    const device = (address, near = true) => ({ address, name: 'Device ' + address, icon: 'input-mouse', near });
    const addresses = (rows) => plain(rows).map((row) => row.address);

    const first = kind.follow([], [device('b'), device('far', false)], true);
    assert.deepEqual(plain(first), [{ address: 'b', name: 'Device b', glyph: 'mouse', paired: false, connected: false, battery: -1 }]);
    const second = kind.follow(first, [device('a'), device('b'), device('c')], true);
    assert.deepEqual(addresses(second), ['b', 'a', 'c']);
    // One that isn't heard any more stays until the system forgets it.
    assert.deepEqual(addresses(kind.follow(second, [device('c'), device('b', false), device('d')], false)), ['b', 'c']);
    assert.deepEqual(addresses(kind.follow(second, [], true)), []);
});
