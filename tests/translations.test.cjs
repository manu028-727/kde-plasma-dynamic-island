const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');

const root = path.join(__dirname, '..');
const id = JSON.parse(fs.readFileSync(path.join(root, 'metadata.json'), 'utf8')).KPlugin.Id;
const languages = fs.readdirSync(path.join(root, 'po')).filter((file) => file.endsWith('.po')).map((file) => file.slice(0, -3));

const text = String.raw`"((?:[^"\\]|\\.)*)"`;
const unquote = (quoted) => JSON.parse(`"${quoted}"`);
const placeholders = (string) => (string.match(/%\d/g) ?? []).sort().join();

// The texts in the QML files, as gettext names them: context, \4, text, \0, plural.
function used() {
    const found = new Map();
    for (const file of fs.readdirSync(path.join(root, 'contents'), { recursive: true }).filter((name) => name.endsWith('.qml'))) {
        const source = fs.readFileSync(path.join(root, 'contents', file), 'utf8');
        for (const match of source.matchAll(new RegExp(String.raw`\bi18n(c?)(p?)\(` + text + `(?:, ${text})?(?:, ${text})?`, 'g'))) {
            const [, context, plural, ...strings] = match;
            const parts = strings.slice(0, 1 + (context ? 1 : 0) + (plural ? 1 : 0)).map(unquote);
            const key = (context ? parts.shift() + '\x04' : '') + parts.join('\0');
            found.set(key, file);
        }
    }
    return found;
}

// A compiled catalogue: a table of texts and one of translations, each with length and place.
function compiled(language) {
    const data = fs.readFileSync(path.join(root, 'contents/locale', language, 'LC_MESSAGES', `plasma_applet_${id}.mo`));
    assert.equal(data.readUInt32LE(0), 0x950412de);
    const string = (table, i) => {
        const length = data.readUInt32LE(table + i * 8);
        const start = data.readUInt32LE(table + i * 8 + 4);
        return data.toString('utf8', start, start + length);
    };
    const [count, texts, translations] = [8, 12, 16].map((at) => data.readUInt32LE(at));
    return new Map(Array.from({ length: count }, (_, i) => [string(texts, i), string(translations, i)]));
}

test('every text is marked in a way that can be collected', () => {
    for (const file of fs.readdirSync(path.join(root, 'contents'), { recursive: true }).filter((name) => /\.(qml|js)$/.test(name))) {
        const source = fs.readFileSync(path.join(root, 'contents', file), 'utf8');
        assert.doesNotMatch(source, /\bi18n[cp]*\((?!")/, file);
        if (file.endsWith('.js'))
            assert.doesNotMatch(source, /\bi18n[cp]*\(/, `${file} has no access to the translations`);
    }
});

for (const language of languages) {
    test(`${language}: every text is translated, and compiled`, () => {
        const catalogue = compiled(language);
        for (const [key, file] of used())
            assert.ok(catalogue.get(key), `run scripts/translations.sh: ${JSON.stringify(key)} from ${file}`);
        assert.equal(catalogue.size, used().size + 1, 'and nothing that is no longer used, apart from the header');
    });

    test(`${language}: numbers and names are filled in where they belong`, () => {
        for (const [key, translation] of compiled(language)) {
            if (key === '')
                continue;
            const original = key.split('\x04').pop().split('\0').pop();
            for (const form of translation.split('\0'))
                assert.equal(placeholders(form), placeholders(original), `${JSON.stringify(original)}: ${form}`);
        }
    });
}

// po/drafts has translations that nobody who speaks the language has read yet.
const drafts = fs.existsSync(path.join(root, 'po/drafts')) ? fs.readdirSync(path.join(root, 'po/drafts')).filter((file) => file.endsWith('.po')).map((file) => file.slice(0, -3)) : [];

// The entries of a file for translators, named as above.
function entries(file) {
    const found = new Map();
    for (const block of fs.readFileSync(path.join(root, file), 'utf8').split('\n\n')) {
        const part = (name) => block.match(new RegExp(`^${name} ((?:"(?:[^"\\\\]|\\\\.)*"\\n?)+)`, 'm'))?.[1].split('\n').filter(Boolean).map((line) => unquote(line.slice(1, -1))).join('');
        const [context, one, many] = [part('msgctxt'), part('msgid'), part('msgid_plural')];
        if (one)
            found.set((context ? context + '\x04' : '') + one + (many ? '\0' + many : ''), many ? [part('msgstr\\[0\\]'), part('msgstr\\[1\\]')] : [part('msgstr')]);
    }
    return found;
}

for (const language of drafts) {
    test(`${language}, a draft: it has the texts of the widget, and is not a part of it`, () => {
        assert.deepEqual([...entries(`po/drafts/${language}.po`).keys()].sort(), [...used().keys()].sort(), 'run scripts/translations.sh');
        assert.ok(!fs.existsSync(path.join(root, 'contents/locale', language)));
        assert.ok(!languages.includes(language));
    });

    test(`${language}, a draft: numbers and names are filled in where they belong`, () => {
        for (const [key, forms] of entries(`po/drafts/${language}.po`)) {
            const original = key.split('\x04').pop().split('\0').pop();
            for (const form of forms.filter(Boolean))
                assert.equal(placeholders(form), placeholders(original), `${JSON.stringify(original)}: ${form}`);
        }
    });
}
