const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');

const ui = path.join(__dirname, '../contents/ui');
const files = fs.readdirSync(ui, { recursive: true }).filter((file) => file.endsWith('.qml'));
const nameOf = (file) => path.basename(file, '.qml');

// Which of the widget's own types a file names: as an element, or as the type of a property.
function uses(file) {
    const source = fs.readFileSync(path.join(ui, file), 'utf8')
        .replace(/\/\*[\s\S]*?\*\//g, '')
        .replace(/^\s*\/\/.*$/gm, '')
        .replace(/"(?:[^"\\\n]|\\.)*"/g, '""');
    const own = new Set([...source.matchAll(/\bcomponent (\w+)\s*:/g)].map((match) => match[1]));
    const found = new Set();
    for (const match of source.matchAll(/\b(?:\w+\.)?([A-Z]\w+)\s*\{|\bproperty\s+(?:list<)?([A-Z]\w+)>?\s+\w|\bcomponent \w+\s*:\s*([A-Z]\w+)|\b(?:instanceof|as)\s+([A-Z]\w+)/g)) {
        const name = match[1] ?? match[2] ?? match[3] ?? match[4];
        if (!own.has(name))
            found.add(name);
    }
    return found;
}

// Not every version of Qt can load two files that name each other: up to 6.9 the whole island is
// missing then. The tests here run with a newer one.
test('no two files need each other', () => {
    // Another file of that name is meant if there is none in the same folder.
    const filesFor = (name, from) => {
        const all = files.filter((file) => nameOf(file) === name && file !== from);
        const near = all.filter((file) => path.dirname(file) === path.dirname(from));
        return near.length > 0 ? near : all;
    };
    const needs = new Map(files.map((file) => [file, [...uses(file)].flatMap((name) => filesFor(name, file))]));
    const done = new Set();
    const visit = (file, way) => {
        assert.ok(!way.includes(file), [...way.slice(way.indexOf(file)), file].join(' needs '));
        if (done.has(file))
            return;

        needs.get(file).forEach((other) => visit(other, [...way, file]));
        done.add(file);
    };
    files.forEach((file) => visit(file, []));
    // It has really looked.
    assert.ok(needs.get('controlcenter/ModuleCard.qml').includes('controlcenter/TileHandles.qml'));
    assert.ok(needs.get('island/IslandSurface.qml').includes('controlcenter/ControlCenterPage.qml'));
});
