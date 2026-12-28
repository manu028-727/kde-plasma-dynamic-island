const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const kdeConnect = load('system/KdeConnectCli.js');

test('KDE Connect devices are read with their state', () => {
    const devices = plain(kdeConnect.parseDevices('- Pixel | 8: 0123_ab (paired and reachable)\n- Tablet: ffee (paired)\n- Tablet: ffee (paired)\n2 devices found\n'));
    assert.deepEqual(devices[0], { name: 'Pixel | 8', id: '0123_ab', status: 'paired, reachable', reachable: true, paired: true });
    assert.deepEqual(devices[1], { name: 'Tablet', id: 'ffee', status: 'paired', reachable: false, paired: true });
    assert.equal(devices.length, 2, 'the summary line is not a device');
    assert.equal(kdeConnect.parseDevices('- Pixel: 01 (paired)\n1 dispositivo trovato\n').length, 1);
});

test('KDE Connect without devices, and its older output', () => {
    assert.deepEqual(plain(kdeConnect.parseDevices('0 devices found\n')), []);
    assert.deepEqual(plain(kdeConnect.parseDevices('')), []);
    const [device] = plain(kdeConnect.parseDevices('Pixel (id: 0123) - reachable\n'));
    assert.deepEqual([device.name, device.id, device.reachable, device.paired], ['Pixel', '0123', true, false]);
});

test('device ids cannot break out of the shell command', () => {
    assert.equal(kdeConnect.shellQuote("a'; rm -rf ~ #"), "'a'\"'\"'; rm -rf ~ #'");
});
