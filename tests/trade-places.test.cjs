const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load } = require('./load-qml-js.cjs');

const { places } = load('island/Trade.js');

const height = 36;
const gap = 7;
const steps = Array.from({ length: 201 }, (_, i) => i / 200);
const close = (a, b, message) => assert.ok(Math.abs(a - b) < 0.01, `${message}: ${a} instead of ${b}`);

for (const [side, left] of [['right', false], ['left', true]]) {
    for (const width of [90, 108, 172, 260]) {
        const inPill = 18;
        const inBubble = left ? -25 : width + 25;

        test(`${side}, ${width} wide: each picture ends where the other one began`, () => {
            const first = places(0, width, height, gap, left);
            const last = places(1, width, height, gap, left);
            close(first.inward, inBubble, 'from the bubble');
            close(first.outward, inPill, 'from the pill');
            close(last.inward, inPill, 'into the pill');
            close(last.outward, inBubble, 'into the bubble');
            for (const end of [first, last]) {
                close(end.apart, 1, 'the bubble is in its place');
                close(end.near, 0, 'they are far from each other');
            }
        });

        test(`${side}, ${width} wide: there is always something black below them`, () => {
            for (const progress of steps) {
                const { inward, outward, apart } = places(progress, width, height, gap, left);
                // The bubble's middle, on its way in and out.
                const bubble = left ? 18 - 43 * apart : width - 18 + 43 * apart;
                for (const middle of [inward, outward]) {
                    const outside = Math.max(18 - middle, middle - (width - 18));
                    assert.ok(Math.min(outside, Math.abs(middle - bubble)) < 1, `at ${progress}: ${middle}, bubble at ${bubble}`);
                }
            }
        });

        test(`${side}, ${width} wide: nothing jumps`, () => {
            let before = places(0, width, height, gap, left);
            for (const progress of steps.slice(1)) {
                const now = places(progress, width, height, gap, left);
                assert.ok(Math.abs(now.inward - before.inward) < (Math.abs(inBubble) + 18) * 0.025, `in, at ${progress}`);
                assert.ok(Math.abs(now.outward - before.outward) < (Math.abs(inBubble) + 18) * 0.025, `out, at ${progress}`);
                assert.ok(Math.abs(now.apart - before.apart) < 0.06, `the bubble, at ${progress}: ${before.apart} to ${now.apart}`);
                before = now;
            }
        });

        test(`${side}, ${width} wide: they meet once, and the bubble is inside then`, () => {
            const meeting = steps.map((progress) => places(progress, width, height, gap, left)).reduce((a, b) => (b.near > a.near ? b : a));
            assert.ok(meeting.near > 0.95, `${meeting.near}`);
            assert.ok(meeting.apart < 0.1, `${meeting.apart}`);
        });
    }
}

test('the bubble swings only a little past its place', () => {
    const furthest = Math.max(...steps.map((progress) => places(progress, 172, height, gap, false).apart));
    assert.ok(furthest > 1 && furthest < 1.06, `${furthest}`);
});
