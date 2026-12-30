const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const text = load('TextUtils.js');

test('cleanText strips markup and decodes entities', () => {
    assert.equal(text.cleanText('<b>Tom &amp; Jerry</b>'), 'Tom & Jerry');
    assert.equal(text.cleanText('&lt;hello&gt;'), '<hello>');
    assert.equal(text.cleanText('&#39;quoted&#39;'), "'quoted'");
    assert.equal(text.cleanText('&#x27;quoted&#x27;'), "'quoted'");
    assert.equal(text.cleanText('a&nbsp;&nbsp;b'), 'a b');
});

test('plainText preserves paragraphs and list items', () => {
    assert.equal(text.plainText('One<br>Two'), 'One\nTwo');
    assert.equal(text.plainText('<p>One</p><p>Two</p>'), 'One\nTwo');
    assert.equal(text.plainText('<ul><li>One</li><li>Two</li></ul>'), '• One\n• Two');
    assert.equal(text.plainText('Line 1\n\n\n\nLine 2'), 'Line 1\n\nLine 2');
});

test('cleanText collapses whitespace and malformed entities stay readable', () => {
    assert.equal(text.cleanText('  a \n\t b  '), 'a b');
    assert.equal(text.cleanText('a &#x110000; b'), 'a \uFFFD b');
    assert.equal(text.cleanText('&amp;lt;'), '&lt;');
});

test('truncate is safe for emoji and accented text', () => {
    assert.equal(text.truncate('😀😀😀😀😀😀', 5), '😀😀😀😀…');
    assert.equal(text.truncate('😀😀', 10), '😀😀');
    assert.equal(text.truncate('hello world', 8), 'hello w…');
    assert.equal(text.truncate('hello', 1), '…');
    assert.equal(text.truncate('hello', 0), '…');
});

test('only tags are taken out', () => {
    assert.equal(text.cleanText('Error in <stdin> while 3 < 5'), 'Error in <stdin> while 3 < 5');
    assert.equal(text.cleanText('a <b>bold</b> <a href="https://example.org">link</a><br/>end'), 'a bold linkend'.replace('linkend', 'link end'));
    // Plasma puts this in front of every message.
    assert.equal(text.plainText('<?xml version="1.0"?><html>Hello <i>you</i></html>'), 'Hello you');
    assert.equal(text.plainText('one<!-- two\nthree -->four'), 'onefour');
});

test('what looks like markup is no markup any more', () => {
    assert.equal(text.literal('<img src="x">'), '<\u2060img src="x">');
    assert.equal(text.literal('Tom & Jerry'), 'Tom & Jerry');
    assert.equal(text.literal(undefined), '');
});
