const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');

const contents = path.join(__dirname, '../contents');
const read = (file) => fs.readFileSync(path.join(contents, file), 'utf8');
const keys = [...read('config/main.xml').matchAll(/<entry name="(\w+)"/g)].map((match) => match[1]);
const pages = [...read('config/config.qml').matchAll(/source: "([^"]+)"/g)].map((match) => match[1]);

// Written by the island itself, not by somebody in the settings.
const internal = ['islandPosition', 'layoutPresets', 'timerMinutes', 'plainTimer', 'deviceStates', 'focusTimer', 'songPosition', 'previousDoNotDisturb', 'previousOsdEnabled'];

test('every setting has its place on exactly one page', () => {
    assert.ok(keys.length > 30 && pages.length > 1);
    for (const key of keys) {
        const found = pages.filter((page) => new RegExp(`property (alias|\\w+) cfg_${key}\\b`).test(read(`ui/${page}`)));
        assert.equal(found.length, internal.includes(key) ? 0 : 1, `${key} on ${found}`);
    }
});

test('no page has a setting that does not exist', () => {
    for (const page of pages) {
        for (const [, key] of read(`ui/${page}`).matchAll(/property (?:alias|\w+) cfg_(\w+)/g))
            assert.ok(keys.includes(key), `${key} on ${page}`);
    }
});

test('the settings of 0.8 are all still there', () => {
    const before = ['controlCenterLayoutJson', 'controlCenterTitle', 'islandPosition', 'positionLocked', 'hideInFullScreen', 'hideWhenIdle', 'islandSizePercent', 'textSizePercent', 'transparencyPercent',
        'levelActivityEnabled', 'alertActivityEnabled', 'microphoneDotEnabled', 'bubbleEnabled', 'bubbleSide', 'bubbleMedia', 'bubbleJobs', 'bubbleTimer', 'cameraSignEnabled', 'timerSoundEnabled',
        'timerMinutes', 'plainTimer', 'deviceStates', 'focusMinutes', 'breakMinutes', 'focusTimer', 'songPosition', 'replaceNotificationPopups', 'replaceLevelPopups', 'previousDoNotDisturb',
        'previousOsdEnabled', 'mediaActivityEnabled', 'notificationActivityEnabled', 'jobActivityEnabled', 'keyboardLayoutActivityEnabled', 'dropToSendEnabled', 'unreadDotEnabled',
        'notificationShowImages', 'notificationBodyCharacterLimit', 'notificationBodyLineLimit', 'notificationPopupDurationSeconds', 'ongoingPopupDurationSeconds'];
    assert.deepEqual(before.filter((key) => !keys.includes(key)), []);
});
