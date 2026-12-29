const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');

const root = path.join(__dirname, '../contents');
const files = fs.readdirSync(root, { recursive: true }).map(String).filter((file) => /\.(qml|js)$/.test(file));

// model.data() is a function. An object that it returns belongs to JavaScript, which deletes it
// some time later. Plasma keeps using it, and crashes. See NotificationCenter.qml.
test('objects of Plasma are never read with a function', () => {
    assert.ok(files.length > 100);
    const roles = /\b(JobDetailsRole|PulseObjectRole|DeviceRole|PlayerRole)\b/;
    const found = files.filter((file) => roles.test(fs.readFileSync(path.join(root, file), 'utf8').replace(/\/\/.*$/gm, '')));
    assert.deepEqual(found, []);
});
