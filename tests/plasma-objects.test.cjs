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

// Names of songs, messages and devices come from elsewhere. As markup, they could load pictures
// from the Internet.
test('no text is drawn as markup', () => {
    assert.match(fs.readFileSync(path.join(root, 'ui/PlasmaLabel.qml'), 'utf8'), /textFormat: Text\.PlainText/);
    for (const file of files.filter((name) => name.endsWith('.qml'))) {
        const source = fs.readFileSync(path.join(root, file), 'utf8');
        assert.doesNotMatch(source, /Text\.(StyledText|RichText|MarkdownText|AutoText)/, file);
        if (/^\s*(QQC2\.Label|Text) \{/m.test(source))
            assert.match(source, /textFormat: Text\.PlainText/, file);

        // These can't be told on every version, so what is in them is made harmless.
        for (const [, value] of source.matchAll(/^\s*(?:QQC2\.ToolTip\.text|mainText|subText): (.*)/gm))
            assert.ok(/^(TextUtils\.literal\(|text$)/.test(value), `${file}: ${value}`);

    }
});
