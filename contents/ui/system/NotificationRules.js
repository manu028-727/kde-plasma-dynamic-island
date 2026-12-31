.pragma library

// What happens with a notification: whether it opens the island, for how long, who comes first,
// and what stays in the list. The same rules as those of Plasma's own pop-ups and history.
//
// A notification is described by { key, app, service, name, critical, low, brief, duringQuiet,
// time }; app is the desktop file and service the notifyrc name, either may be empty.

// That many take turns. Any more are summed up in one message.
const TURNS = 3;
// How long each is shown while others wait, in milliseconds.
const SHORT = 2500;
// Stands for the message that sums up several.
const SUMMARY = "summary";

function isListed(one, list) {
    return one.app.length > 0 && list.apps.includes(one.app) || one.service.length > 0 && list.services.includes(one.service);
}

// The settings are { popupsOff, historyOff, quietOff: { apps, services }, lowPopups, lowHistory,
// criticalInQuiet }. quietOff lists those that "Do not disturb" doesn't apply to.
function mayOpen(one, settings, quiet) {
    if (isListed(one, settings.popupsOff))
        return false;

    if (!quiet)
        return !one.low || settings.lowPopups;

    return isListed(one, settings.quietOff) || one.critical && settings.criticalInQuiet;
}

function isKept(one, settings) {
    if (one.brief || one.low && !settings.lowHistory)
        return false;

    // Nobody has seen what came during "Do not disturb".
    return one.duringQuiet || !isListed(one, settings.historyOff);
}

// The application can ask for a time, in milliseconds. -1 leaves it to the island, and 0 asks
// for a notification that stays; only a critical one does.
function duration(asked, usual) {
    if (asked > 0)
        return Math.max(2000, Math.min(30000, asked));

    return asked === 0 ? 2 * usual : usual;
}

// ---- Taking turns ----
//
// now is the one being shown, "" for none. waiting come next, and summed go into the message
// that sums them up. Every function returns a new state.

function none() {
    return { "now": "", "waiting": [], "summed": [] };
}

function arrive(turns, key, critical, isCritical) {
    if (turns.now === key || turns.waiting.includes(key) || turns.summed.includes(key))
        return turns;

    if (critical) {
        const first = turns.waiting.findIndex((other) => !isCritical(other));
        const at = first < 0 ? turns.waiting.length : first;
        return Object.assign({}, turns, { "waiting": [...turns.waiting.slice(0, at), key, ...turns.waiting.slice(at)] });
    }
    if (turns.summed.length > 0)
        return Object.assign({}, turns, { "summed": [...turns.summed, key] });

    const normal = turns.waiting.filter((other) => !isCritical(other));
    if (normal.length + (turns.now !== "" ? 1 : 0) < TURNS)
        return Object.assign({}, turns, { "waiting": [...turns.waiting, key] });

    return Object.assign({}, turns, { "waiting": turns.waiting.filter(isCritical), "summed": [...normal, key] });
}

function next(turns) {
    // Its message was the one shown.
    const summed = turns.now === SUMMARY ? [] : turns.summed;
    if (turns.waiting.length > 0)
        return { "now": turns.waiting[0], "waiting": turns.waiting.slice(1), "summed": summed };

    if (summed.length > 1)
        return { "now": SUMMARY, "waiting": [], "summed": summed };

    return { "now": summed[0] ?? "", "waiting": [], "summed": [] };
}

// Those that are gone, for example because the application took them back.
function without(turns, isThere) {
    const waiting = turns.waiting.filter(isThere);
    const summed = turns.summed.filter(isThere);
    const now = turns.now === "" || turns.now === SUMMARY && summed.length > 0 || turns.now !== SUMMARY && isThere(turns.now) ? turns.now : "";
    if (now === turns.now && waiting.length === turns.waiting.length && summed.length === turns.summed.length)
        return turns;

    return { "now": now, "waiting": waiting, "summed": summed };
}

function isOver(turns) {
    return turns.now === "" && turns.waiting.length === 0 && turns.summed.length === 0;
}

// ---- The list ----

// Plasma is asked for this order as well, but 6.3 gives them the other way round.
function newestFirst(all) {
    return Array.from(all).sort((one, other) => other.time - one.time);
}

// By application, the newest first, as they are in all. Not by what is new: then they would
// change places as soon as one of them is opened.
function groups(all, isNew) {
    const found = {};
    const order = [];
    for (const one of all) {
        const id = one.app || one.service || one.name;
        if (!found[id]) {
            found[id] = { "id": id, "name": one.name, "keys": [], "fresh": 0 };
            order.push(found[id]);
        }
        found[id].keys.push(one.key);
        if (isNew(one))
            found[id].fresh++;

    }
    return order;
}

// "Mail, Messages and 2 more" needs the names once each, newest first.
function namesOf(all) {
    return all.map((one) => one.name).filter((name, i, names) => name.length > 0 && names.indexOf(name) === i);
}
