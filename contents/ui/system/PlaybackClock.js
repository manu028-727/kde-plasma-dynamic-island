.pragma library

// Where a song is. Players don't announce that and have to be asked, and some don't count
// either: they repeat what they said at the last pause or jump until the next one. So this
// counts by itself, and follows the player whenever it says something new.
//
// Positions are in microseconds, as players give them, and "now" is in milliseconds.

function start(position, playing, now) {
    return {
        "base": position,
        "since": now,
        "playing": playing,
        "rate": 1,
        "reported": position,
        "resumed": -Infinity
    };
}

function elapsed(clock, now) {
    return clock.playing ? Math.max(0, now - clock.since) * 1000 * clock.rate : 0;
}

function at(clock, length, now) {
    const position = clock.base + elapsed(clock, now);
    return length > 0 ? Math.min(length, position) : position;
}

function continued(clock, now, changes) {
    return Object.assign({}, clock, { "base": clock.base + elapsed(clock, now), "since": now }, changes);
}

// The player's answer. The same one again is no news.
function report(clock, position, now) {
    if (position === clock.reported)
        return clock;

    // Players that don't know say 0 when they go on after a pause.
    if (position === 0 && clock.playing && now - clock.resumed < 1500)
        return Object.assign({}, clock, { "reported": 0 });

    return Object.assign({}, clock, { "base": position, "since": now, "reported": position });
}

function play(clock, playing, now) {
    if (playing === clock.playing)
        return clock;

    return continued(clock, now, { "playing": playing, "resumed": playing ? now : clock.resumed });
}

function setRate(clock, rate, now) {
    return continued(clock, now, { "rate": rate > 0 ? rate : 1 });
}

function nextSong(clock, now) {
    return Object.assign({}, clock, { "base": 0, "since": now, "resumed": -Infinity });
}

// A song that is repeated starts again without a word. Not for players that stay at the end.
function repeat(clock, length, now) {
    const past = clock.base + elapsed(clock, now) - length;
    if (length <= 0 || past < 2000000 || clock.reported > length - 2000000)
        return clock;

    return Object.assign({}, clock, { "base": past % length, "since": now });
}
