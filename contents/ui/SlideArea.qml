import QtQuick
import "theme"

// What a slider is pulled with. The pointer sets it wherever it is pressed. A finger may be about
// to scroll the page, so a slider that lies down waits: until the finger moves along it, or is
// lifted without having moved.
MouseArea {
    id: area

    property bool upright: false
    // A press here means something else, as long as it doesn't move. Gets a point.
    property var elsewhere: (point) => false

    // Pressed here last, so the slider needs no frame for the keyboard.
    property bool byMouse: false
    property bool sliding: false
    property bool byFinger: false
    // The finger went another way first, so this isn't for the slider any more.
    property bool astray: false
    property point start: Qt.point(0, 0)
    readonly property int slop: 8

    // To this place, of a mouse event.
    signal slid(var mouse)
    // Let go after that.
    signal done()
    // Not meant for the slider, see above.
    signal tapped()

    // Off before a press: the page has to hear of one to be able to scroll with it.
    preventStealing: upright || pressed && (sliding || !byFinger)
    onPressed: (mouse) => {
        byMouse = true;
        byFinger = !upright && mouse.source !== Qt.MouseEventNotSynthesized;
        astray = false;
        start = Qt.point(mouse.x, mouse.y);
        sliding = !byFinger && !elsewhere(start);
        if (sliding)
            slid(mouse);

    }
    onPositionChanged: (mouse) => {
        if (!pressed || astray)
            return ;

        const dx = Math.abs(mouse.x - start.x);
        const dy = Math.abs(mouse.y - start.y);
        if (byFinger ? dx > slop && dx > dy : dx + dy > Theme.px(4))
            sliding = true;
        else if (byFinger && !sliding && dy > slop)
            astray = true;

        if (sliding)
            slid(mouse);

    }
    onReleased: (mouse) => {
        if (astray)
            return ;

        if (!sliding && elsewhere(start)) {
            tapped();
            return ;
        }
        if (!sliding)
            slid(mouse);

        sliding = false;
        done();
    }
    onCanceled: sliding = false
}
