const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');
const { load, plain } = require('./load-qml-js.cjs');

const glyphs = load('glyphs.js');
const names = plain(glyphs.names());
const ui = path.join(__dirname, '../contents/ui');

test('every symbol is drawn inside its grid', () => {
    for (const name of names) {
        const drawing = glyphs.line(name) + glyphs.fill(name);
        assert.match(drawing, /^M/, name);
        for (const [, x, y] of drawing.matchAll(/M(-?[\d.]+) (-?[\d.]+)/g))
            assert.ok(x >= 0 && x <= 24 && y >= 0 && y <= 24, `${name} starts at ${x}, ${y}`);
    }
    assert.equal(glyphs.line('gone') + glyphs.fill('gone'), '');
});

test('every symbol used in the interface exists', () => {
    const files = fs.readdirSync(ui, { recursive: true }).filter((file) => /\.(qml|js)$/.test(file));
    for (const file of files) {
        const source = fs.readFileSync(path.join(ui, file), 'utf8');
        for (const [line] of source.matchAll(/^.*\b(glyph|glyphName|"glyph"|\w+Glyph)\s*:(?!:).*$/gm)) {
            for (const [, name] of line.slice(line.indexOf(':')).matchAll(/"([a-z][a-z-]*)"/g))
                assert.ok(names.includes(name) || /===/.test(line) && !names.includes(name), `${file}: ${name}`);
        }
    }
});
