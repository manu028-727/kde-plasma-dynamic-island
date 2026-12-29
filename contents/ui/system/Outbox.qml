import QtQuick
import "DropContent.js" as DropContent
import "KdeConnectCli.js" as KdeConnectCli

// What is dropped on the island to be sent to a device of KDE Connect:
//   - Something is held over the island. After a moment it opens with a field for each device.
//   - It is dropped on one of them, or beside them. Then the island stays open and asks.
//   - The device gets it, or it waits here until the device is there.
// The files are only read by KDE Connect. Here are only their addresses, and only until they
// are sent.
Item {
    id: outbox

    required property var kdeConnect
    required property var commands
    // Whether the island takes something now.
    property bool open: true

    // "", "dragging" while something is held over the open island, or "choosing" once it was
    // dropped and nobody knows for whom.
    property string phase: ""
    // What was dropped, while choosing.
    property var content: null

    signal opened()
    signal sent(string name, var content)
    signal waits(string name)
    signal gaveUp(string name)
    // Nothing of it can be sent.
    signal refused()

    // ---- For whom ----

    readonly property var candidates: kdeConnect.devices.filter((device) => device.paired && (device.reachable ? device.canSend : kdeConnect.watches))
    readonly property int limit: 8
    // Those that are shown. They keep their places while the island is open, or something
    // could be dropped on the wrong one.
    property var targets: []
    // The one under the pointer.
    property string aim: ""
    // Who gets it if it is dropped now. The only one takes what is dropped anywhere on the island.
    readonly property string aimedAt: phase === "dragging" && targets.length === 1 && candidates.length === 1 ? targets[0].deviceId : aim

    function nameOf(id) {
        return kdeConnect.deviceById(id)?.name ?? targets.find((one) => one.deviceId === id)?.name ?? "";
    }

    // ---- While it is held ----

    // The DropCatcher.qml that has it. One reports that it is gone before or after the next one
    // reports that it has come.
    property var holder: null

    function enter(catcher) {
        if (phase === "choosing" || phase === "" && (!open || candidates.length === 0))
            return false;

        holder = catcher;
        aim = catcher.deviceId;
        leaveTimer.stop();
        if (phase === "" && !openTimer.running) {
            // Where KDE Connect's module is missing, the devices are only known from the last time.
            kdeConnect.refresh();
            openTimer.restart();
        }
        return true;
    }

    // The pointer is somewhere else. Not at once: the pill also loses it for a moment when the
    // open island takes over.
    function leave(catcher) {
        letGo(catcher, 450);
    }

    // Its window was closed under the pointer, because the island goes on in another one. That
    // one only hears of it once the pointer moves, and somebody may be holding still.
    function lose(catcher) {
        letGo(catcher, 3000);
    }

    function letGo(catcher, grace) {
        if (holder !== catcher)
            return ;

        holder = null;
        aim = "";
        openTimer.stop();
        if (phase !== "dragging")
            return ;

        leaveTimer.interval = grace;
        leaveTimer.restart();
    }

    function show(next) {
        if (phase === "")
            targets = candidates.slice(0, limit).map((device) => ({ "deviceId": device.deviceId, "name": device.name, "type": device.type }));

        phase = next;
        opened();
    }

    // Not on the way to somewhere else.
    Timer {
        id: openTimer

        interval: 250
        onTriggered: outbox.show("dragging")
    }

    Timer {
        id: leaveTimer

        onTriggered: outbox.putAway()
    }

    // ---- Once it is dropped ----

    function drop(catcher, urls, text) {
        holder = null;
        openTimer.stop();
        leaveTimer.stop();
        const id = catcher.deviceId || (candidates.length === 1 ? candidates[0].deviceId : "");
        const all = DropContent.read(urls, text);
        const command = DropContent.check(all.files, KdeConnectCli.shellQuote);
        if (command === "")
            take(id, all);
        else
            commands.run(command, (answer) => take(id, DropContent.withoutRefused(all, answer)));
    }

    function take(id, what) {
        aim = "";
        if (DropContent.count(what) === 0) {
            putAway();
            refused();
        } else if (id !== "") {
            putAway();
            give(id, what);
        } else {
            content = what;
            show("choosing");
        }
    }

    // The answer to "for whom?".
    function choose(id) {
        const what = content;
        if (phase !== "choosing" || !what)
            return ;

        putAway();
        give(id, what);
    }

    function putAway() {
        phase = "";
        content = null;
        aim = "";
    }

    function give(id, what) {
        const device = kdeConnect.deviceById(id);
        if (device?.reachable && device.canSend) {
            hand(device, what);
            return ;
        }
        const name = nameOf(id);
        const before = waiting.find((one) => one.deviceId === id);
        now = Date.now();
        waiting = waiting.filter((one) => one !== before).concat({
            "deviceId": id,
            "name": name,
            "content": before ? DropContent.together(before.content, what) : what,
            "until": now + patience
        });
        waits(name);
    }

    function hand(device, what) {
        const urls = what.files.concat(what.links);
        if (urls.length > 0)
            device.sendFiles(urls);

        if (what.text.length > 0)
            device.sendText(what.text);

        sent(device.name, what);
    }

    // ---- For a device that isn't there ----

    // { deviceId, name, content, until }, one for each device.
    property var waiting: []
    property int patience: 600000
    property double now: 0
    readonly property var ready: waiting.filter((one) => {
        const device = kdeConnect.deviceById(one.deviceId);
        return device !== null && device.reachable && device.canSend;
    })

    onReadyChanged: {
        if (ready.length > 0)
            Qt.callLater(deliver);

    }

    function deliver() {
        const arrived = ready;
        waiting = waiting.filter((one) => !arrived.includes(one));
        arrived.forEach((one) => hand(kdeConnect.deviceById(one.deviceId), one.content));
    }

    function cancel(id) {
        waiting = waiting.filter((one) => one.deviceId !== id);
    }

    // How much of its time is left, from 1 to 0.
    function timeLeft(one) {
        return Math.max(0, Math.min(1, (one.until - now) / patience));
    }

    Timer {
        interval: Math.min(10000, outbox.patience / 4)
        repeat: true
        running: outbox.waiting.length > 0
        onTriggered: {
            outbox.now = Date.now();
            const over = outbox.waiting.filter((one) => one.until <= outbox.now);
            if (over.length === 0)
                return ;

            outbox.waiting = outbox.waiting.filter((one) => !over.includes(one));
            over.forEach((one) => outbox.gaveUp(one.name));
        }
    }

    // ---- In words ----

    function wordsFor(what) {
        const count = DropContent.count(what);
        switch (DropContent.kind(what)) {
        case "file":
            return i18np("%1 file", "%1 files", count);
        case "link":
            return i18np("%1 link", "%1 links", count);
        case "text":
            return i18nc("something that is sent, like 2 files", "text");
        default:
            return i18np("%1 item", "%1 items", count);
        }
    }

    // At the beginning of a line.
    function titleFor(what) {
        const words = wordsFor(what);
        return words.charAt(0).toUpperCase() + words.slice(1);
    }

    function glyphFor(what) {
        const kind = DropContent.kind(what);
        return kind === "link" ? "network" : kind === "text" ? "message" : "file";
    }
}
