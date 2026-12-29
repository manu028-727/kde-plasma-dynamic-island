const assert = require('node:assert/strict');
const { test } = require('node:test');
const { execFileSync } = require('node:child_process');
const { mkdtempSync, mkdirSync, writeFileSync, rmSync } = require('node:fs');
const { tmpdir } = require('node:os');
const { join } = require('node:path');
const { pathToFileURL } = require('node:url');
const { load, plain } = require('./load-qml-js.cjs');

const drop = load('system/DropContent.js');
const { shellQuote } = load('system/KdeConnectCli.js');
const read = (urls, text) => plain(drop.read(urls, text));

test('files, links and what can be neither', () => {
    assert.deepEqual(read(['file:///a.txt', 'https://example.org/', 'smb://server/x', 'trash:/y', 'mailto:a@example.org'], 'ignored'), {
        files: ['file:///a.txt'], links: ['https://example.org/', 'mailto:a@example.org'], text: '', refused: 2,
    });
    assert.equal(drop.count(drop.read(['smb://server/x'], 'x')), 0);
});

test('a text, and one that is a link', () => {
    assert.deepEqual(read([], '  See you at eight \n'), { files: [], links: [], text: 'See you at eight', refused: 0 });
    assert.deepEqual(read([], ' https://example.org/a?b=c\n').links, ['https://example.org/a?b=c']);
    assert.equal(read([], 'look: https://example.org').text, 'look: https://example.org');
    assert.equal(drop.count(drop.read([], '   ')), 0);
    assert.equal(drop.count(drop.read([], undefined)), 0);
});

test('the list of addresses as programs pass it on', () => {
    assert.deepEqual(plain(drop.addresses('# comment\r\nfile:///a\r\nfile:///b%20c\r\n')), ['file:///a', 'file:///b%20c']);
    assert.deepEqual(plain(drop.addresses(undefined)), []);
});

test('what it is called', () => {
    const kind = (urls, text) => drop.kind(drop.read(urls, text));
    assert.equal(kind(['file:///a', 'file:///b']), 'file');
    assert.equal(kind(['https://example.org']), 'link');
    assert.equal(kind([], 'hello'), 'text');
    assert.equal(kind(['file:///a', 'https://example.org']), 'item');
});

test('more for the same device goes along, but nothing twice', () => {
    const one = drop.read(['file:///a', 'file:///b']);
    const both = plain(drop.together(drop.together(one, drop.read(['file:///b', 'https://example.org'])), drop.read([], 'hello')));
    assert.deepEqual(both, { files: ['file:///a', 'file:///b'], links: ['https://example.org'], text: 'hello', refused: 0 });
    assert.equal(drop.count(both), 4);
});

test('paths', () => {
    assert.equal(drop.path('file:///a%20b/%C3%A8.txt'), '/a b/è.txt');
    assert.equal(drop.path('file://localhost/a'), '/a');
    assert.equal(drop.path('file:///100%/x'), '/100%/x', 'not encoded properly');
});

test('folders are left out, with any name', () => {
    const folder = mkdtempSync(join(tmpdir(), 'island-'));
    try {
        const names = ["it's $HOME `x` 100%.txt", 'two\nlines.txt', '-n.txt'];
        names.forEach((name) => writeFileSync(join(folder, name), 'x'));
        mkdirSync(join(folder, 'sub folder'));
        const urls = [...names, 'sub folder', 'gone.txt'].map((name) => pathToFileURL(join(folder, name)).href);
        const content = drop.read(urls);
        const answer = execFileSync('sh', ['-c', drop.check(content.files, shellQuote)], { encoding: 'utf8' });
        const left = plain(drop.withoutRefused(content, answer));
        assert.deepEqual(left.files, urls.slice(0, 3));
        assert.equal(left.refused, 2);
    } finally {
        rmSync(folder, { recursive: true });
    }
});

test('no check without files, with too many, or without an answer', () => {
    assert.equal(drop.check([], shellQuote), '');
    assert.equal(drop.check(Array(5000).fill('file:///some/rather/long/name.txt'), shellQuote), '');
    const content = drop.read(['file:///a', 'file:///b']);
    assert.deepEqual(plain(drop.withoutRefused(content, '')), plain(content));
});
