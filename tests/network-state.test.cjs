const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const network = load('system/NetworkState.js');
const words = { wired: 'Wired', wifi: 'Wi-Fi', mobile: 'Mobile', network: 'Network', hiddenNetwork: 'Hidden network', connected: 'Connected', notConnected: 'Not connected',
    disconnected: 'Disconnected', disabled: 'Disabled', offline: 'Offline', noConnection: 'No active connection', wifiDisabled: 'Wi-Fi disabled', networkingDisabled: 'Networking disabled', percent: (value) => `${value}%` };
const state = (devices = '', addresses = '', wifi = '', enabled = true, wireless = true) => network.summarize(
    network.parseDevices(devices), network.parseAddresses(addresses), network.parseWifi(wifi), enabled, wireless, words);

const wifiDevice = 'wifi:wlan0:connected:Home';
const wiredDevice = 'ethernet:eth0:connected:Office';

test('enabled networking and nearby access points do not imply a connection', () => {
    const result = state('', '', ':Nearby:99:wlan0');
    assert.equal(result.connected, false);
    assert.equal(result.summary, 'Disconnected');
    assert.equal(result.signal, -1);
    assert.equal(result.wifiSummary, 'Not connected');
});

test('disabled networking hides cached connections, addresses and signal', () => {
    const result = state(wifiDevice, 'GENERAL.DEVICE:wlan0\nIP4.ADDRESS[1]:192.0.2.1/24', '*:Home:80:wlan0', false);
    assert.equal(result.connected, false);
    assert.equal(result.summary, 'Offline');
    assert.equal(result.address, '');
    assert.equal(result.signal, -1);
    assert.equal(result.detail, 'Networking disabled');
});

test('disabling Wi-Fi retains a wired connection and clears wireless data', () => {
    const result = state(wifiDevice + '\n' + wiredDevice, '', '*:Home:80:wlan0', true, false);
    assert.equal(result.summary, 'Office');
    assert.equal(result.title, 'Wired');
    assert.equal(result.wifiSummary, 'Disabled');
    assert.equal(result.wifiSignal, -1);
    assert.equal(state(wifiDevice, '', '*:Home:80:wlan0', true, false).connected, false);
});

test('signal comes from the active access point on the selected Wi-Fi device', () => {
    const result = state(wifiDevice, '', ':Nearby:99:wlan0\n:Other:95:wlan0\n:Guest:90:wlan0\n*:Second adapter:88:wlan1\n*:Home:42:wlan0');
    assert.equal(result.signal, 42);
    assert.equal(result.wifiSummary, 'Home');
});

test('zero is a valid signal and missing or invalid signal stays unknown', () => {
    for (const signal of ['', 'NaN', 'Infinity', '--'])
        assert.equal(state(wifiDevice, '', `*:Home:${signal}:wlan0`).signal, -1);
    assert.equal(state(wifiDevice, '', '*:Home:0:wlan0').signal, 0);
    assert.equal(state(wifiDevice, '', '*:Home:150:wlan0').signal, 100);
    assert.equal(state(wifiDevice, '', '*:Home:-10:wlan0').signal, 0);
});

test('IP address belongs to the selected interface, even after loopback and virtual interfaces', () => {
    const result = state('bridge:docker0:connected (externally):Docker\n' + wiredDevice,
        'GENERAL.DEVICE:lo\nIP4.ADDRESS[1]:127.0.0.1/8\nGENERAL.DEVICE:docker0\nIP4.ADDRESS[1]:172.17.0.1/16\nGENERAL.DEVICE:eth0\nIP4.ADDRESS[1]:192.0.2.10/24');
    assert.equal(result.summary, 'Office');
    assert.equal(result.address, '192.0.2.10');
    assert.ok(!result.detail.includes('127.0.0.1'));
    assert.ok(result.detail.includes('eth0 192.0.2.10'));
});

test('IPv6-only connections show an address and IPv4 is preferred when available', () => {
    const addresses = 'GENERAL.DEVICE:wlan0\nIP6.ADDRESS[1]:2001\\:db8\\:\\:1/64';
    assert.equal(state(wifiDevice, addresses).address, '2001:db8::1');
    assert.equal(state(wifiDevice, addresses + '\nIP4.ADDRESS[1]:192.0.2.2/24').address, '192.0.2.2');
});

test('loopback, disconnected, connecting and malformed records are excluded', () => {
    const devices = 'loopback:lo:connected (externally):lo\nethernet:eth0:disconnected:--\nwifi:wlan0:connecting (prepare):Home\ninvalid';
    assert.equal(state(devices).connected, false);
    assert.equal(network.parseWifi('invalid').length, 0);
    assert.equal(network.parseAddresses('IP4.ADDRESS[1]:192.0.2.2/24').length, 0);
    assert.equal(state(null, null, null).connected, false);
});

test('escaped names, CRLF, and names resembling connection types are preserved', () => {
    const devices = String.raw`wifi:wlan0:connected:Wired Cafe\: \\back` + '\r\n';
    const wifi = String.raw`*:<b>Cafe\: \\back</b>:75:wlan0` + '\r\n';
    const result = state(devices, '', wifi);
    assert.equal(result.title, 'Wi-Fi');
    assert.equal(result.summary, String.raw`Wired Cafe: \back`);
    assert.equal(result.wifiSummary, String.raw`<b>Cafe: \back</b>`);
    assert.equal(network.splitFields(String.raw`a:b\\c`)[1], String.raw`b\c`);
});

test('mobile and virtual connections are not labeled as wireless', () => {
    assert.equal(state('gsm:wwan0:connected:Carrier').title, 'Mobile');
    const result = state('tun:tun0:connected (externally):Wired VPN');
    assert.equal(result.detailLine, 'Connected');
    assert.equal(result.title, 'Network');
});

test('stale access points alone and addresses from disconnected interfaces are hidden', () => {
    const result = state(wiredDevice, 'GENERAL.DEVICE:wlan0\nIP4.ADDRESS[1]:192.0.2.4/24', '*:Old Wi-Fi:80:wlan0');
    assert.equal(result.address, '');
    assert.equal(result.signal, -1);
    assert.equal(result.wifiSignal, -1);
    assert.equal(result.wifiSummary, 'Not connected');
});

test('VPNs are listed by name, connected or not, and nothing else is', () => {
    const vpns = network.parseVpns('Home:1:802-11-wireless:yes\nWork\\: office:2:vpn:no\nCabin:3:wireguard:yes\nvirbr0:4:bridge:yes\n\nbroken');
    assert.deepEqual(JSON.parse(JSON.stringify(vpns)), [{ name: 'Cabin', uuid: '3', active: true }, { name: 'Work: office', uuid: '2', active: false }]);
    assert.equal(network.parseVpns('').length, 0);
    // The id is used in a command.
    assert.equal(network.parseVpns('Bad:1; echo x:vpn:no').length, 0);
});

test('the list has every real connection, with its address, and no local bridges', () => {
    const { connections } = state(`${wifiDevice}\n${wiredDevice}\nbridge:virbr0:connected (externally):virbr0`, 'GENERAL.DEVICE:eth0\nIP4.ADDRESS[1]:192.0.2.7/24', '*:Home:80:wlan0');
    assert.deepEqual(JSON.parse(JSON.stringify(connections)), [
        { type: 'ethernet', glyph: 'ethernet', name: 'Office', kind: 'Wired', address: '192.0.2.7' },
        { type: 'wifi', glyph: 'wifi', name: 'Home', kind: 'Wi-Fi 80%', address: '' }
    ]);
});

test('the bridge of a virtual machine is no connection', () => {
    assert.equal(state('bridge:virbr0:connected (externally):virbr0').connected, false);
    // One that somebody set up is.
    assert.equal(state('bridge:br0:connected:Bridge').summary, 'Bridge');
});

const near = (ssid, more) => ({ name: ssid, ssid, signal: 60, security: 'wpa', state: '', connectionPath: '', devicePath: 'd', specificPath: 'ap', uuid: '', ...more });
const names = (list) => Array.from(list).map((one) => one.ssid);

test('Wi-Fi nearby: each network once, the one in use first, then the known ones, then the strongest', () => {
    const list = network.nearbyFrom([
        near('Weak', { signal: 10 }), near('Strong', { signal: 90 }), near('Known', { signal: 30, uuid: 'k' }), near('Mine', { signal: 40, uuid: 'm', state: 'connected' }),
        // Another access point of the same one, and one that is set up but not here.
        near('Mine', { signal: 95 }), near('Far away', { uuid: 'f', specificPath: '' }), near('Far too', { uuid: 'g', specificPath: '/' }), near('', { signal: 99 })
    ]);
    assert.deepEqual(names(list), ['Mine', 'Known', 'Strong', 'Weak']);
    assert.deepEqual([list[0].known, list[0].state, list[2].known], [true, 'connected', false]);
    assert.equal(network.nearbyFrom([]).length, 0);
});

test('a little more or less signal moves nothing', () => {
    const at = (one, other) => names(network.nearbyFrom([near('Alpha', { signal: one }), near('Beta', { signal: other })]));
    assert.deepEqual(at(60, 62), ['Alpha', 'Beta']);
    assert.deepEqual(at(62, 60), ['Alpha', 'Beta']);
    assert.deepEqual(at(20, 90), ['Beta', 'Alpha']);
});

test('what can be a password for a network', () => {
    assert.equal(network.passwordFits('wpa', 'short12'), false);
    assert.equal(network.passwordFits('wpa', 'long enough'), true);
    assert.equal(network.passwordFits('wpa', 'x'.repeat(63)), true);
    assert.equal(network.passwordFits('wpa', 'x'.repeat(64)), false);
    assert.equal(network.passwordFits('wpa', 'a1'.repeat(32)), true, 'the key itself');
    assert.equal(network.passwordFits('wep', 'abcde'), true);
    assert.equal(network.passwordFits('wep', 'abcdef'), false);
    assert.equal(network.passwordFits('sae', 'x'), true);
    assert.equal(network.passwordFits('sae', ''), false);
});

test('the symbol says how strong it is', () => {
    assert.deepEqual([100, 61, 60, 31, 30, 0].map((signal) => network.signalGlyph(signal)), ['wifi', 'wifi', 'wifi-middle', 'wifi-middle', 'wifi-low', 'wifi-low']);
});
