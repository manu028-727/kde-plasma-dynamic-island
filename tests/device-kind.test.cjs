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
