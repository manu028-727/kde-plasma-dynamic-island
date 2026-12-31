.pragma library
.import "Spring.js" as Spring

// Where the two round pictures are while the pill and the bubble change places.
//
// progress goes from 0 to 1. The pill is width by height, and the bubble is as high as the pill,
// gap away from it. Returns the middle of both pictures, measured from the pill's left edge:
// inward goes from the bubble into the pill, outward the other way. The bubble goes along with
// whichever is further out: apart is how far, from 0, inside the pill, to 1, in its place. near
// goes from 0 to 1 and back, and is 1 where the pictures meet.
function places(progress, width, height, gap, toTheLeft) {
    const inPill = height / 2;
    const inBubble = toTheLeft ? -gap - height / 2 : width + gap + height / 2;
    const edge = toTheLeft ? height / 2 : width - height / 2;
    // On the left, the bubble is right next to the picture in the pill. There is no way past each
    // other, so one goes in before the other one comes out.
    const goesIn = toTheLeft ? progress / 0.56 : progress;
    const goesOut = toTheLeft ? (progress - 0.44) / 0.56 : progress;
    const inward = inBubble + (inPill - inBubble) * Spring.curve(goesIn, 0.45, 0, 0.4, 1);
    // A little past its place and back, like the bubble when it comes out.
    const outward = inPill + (inBubble - inPill) * Spring.curve(goesOut, 0.42, 0, 0.4, 1.1);
    const out = (middle) => (middle - edge) / (inBubble - edge);
    const close = 1 - Math.min(1, Math.abs(inward - outward) / Math.abs(inBubble - inPill));
    return {
        "inward": inward,
        "outward": outward,
        "apart": Math.max(0, out(inward), out(outward)),
        "near": close * close * (3 - 2 * close)
    };
}
