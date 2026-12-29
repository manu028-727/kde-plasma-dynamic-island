import QtQuick
import "../theme"
import "Spring.js" as Spring

// The outline of the island while it changes size, in the coordinates of the desktop. Every
// edge is a spring of its own, so the shape grows out of wherever it is.
QtObject {
    id: shape

    property rect target: Qt.rect(0, 0, 0, 0)
    property bool opening: true
    // How far an edge swings past its place, in pixels. The windows leave room for it.
    readonly property int overshoot: 5

    property real left: 0
    property real top: 0
    property real right: 0
    property real bottom: 0
    readonly property real width: right - left
    readonly property real height: bottom - top

    // How round the corners are. A pill is as round as it can be anyway.
    property real corner: 0
    property real cornerTarget: Theme.radiusActivity

    property var speeds: [0, 0, 0, 0, 0]
    property var damping: [1, 1, 1, 1, 1]
    // Where the springs are pulled to, see Spring.js.
    property var leads: [0, 0, 0, 0, 0]
    property real swing: Theme.openingSwing
    readonly property real lag: 0.028
    property bool moving: false

    signal settled()

    function edges(rect) {
        return [rect.x, rect.y, rect.x + rect.width, rect.y + rect.height];
    }

    function goals() {
        return edges(target).concat(cornerTarget);
    }

    function take(values) {
        [left, top, right, bottom, corner] = values;
    }

    function jumpTo(rect) {
        target = rect;
        take(goals());
        leads = goals();
        speeds = [0, 0, 0, 0, 0];
        moving = false;
    }

    // It starts after `wait` milliseconds.
    property real pause: 0

    function moveTo(rect, isOpening, wait) {
        target = rect;
        pause = wait ?? 0;
        opening = isOpening;
        if (!Theme.animated) {
            jumpTo(rect);
            Qt.callLater(settled);
            return ;
        }
        const now = [left, top, right, bottom, corner];
        const ways = goals().map((goal, i) => goal - now[i]);
        damping = ways.map((way) => Spring.dampingFor(way, isOpening ? 0.03 : 0, overshoot));
        // All of them arrive together.
        swing = Theme.swingFor(Math.max(...ways.map(Math.abs)), isOpening);
        if (!moving)
            leads = now;

        moving = true;
    }

    // By this many milliseconds, see Beat.qml.
    function step(ms) {
        if (moving && pause > 0)
            pause -= ms;
        else if (moving)
            advance(ms / 1000 / Theme.speed);

    }

    function advance(seconds) {
        const goal = goals();
        const now = [left, top, right, bottom, corner].map((edge, i) => Spring.follow({ "x": edge, "v": speeds[i], "lead": leads[i] }, goal[i], seconds, swing, damping[i], lag));
        if (now.every((edge, i) => Spring.atRest(edge, goal[i]))) {
            jumpTo(target);
            settled();
            return ;
        }
        speeds = now.map((edge) => edge.v);
        leads = now.map((edge) => edge.lead);
        take(now.map((edge) => edge.x));
    }
}
