import QtQuick
import org.kde.kirigami as Kirigami
import "IslandPlacement.js" as Placement

// Knows where the pill rests and moves it while it is dragged.
//
// A drag goes through these phases:
//   dragging  the pill follows the pointer, at most once per frame
//   settling  let go: a short glide to a place that is fully on one screen
//   landing   the resting window has been moved there and is about to be drawn
QtObject {
    id: mover

    property var screens: []
    property string homeScreen: ""
    property string savedText: ""
    property real pillWidth: 1
    property real pillHeight: 1
    // For the bubble next to it, 0 if there is none.
    property real bubbleRoom: 0
    property string preferredSide: "right"

    signal positionChosen(string text)

    readonly property var saved: Placement.parseSaved(savedText)
    readonly property var current: Placement.resolve(saved, screens, homeScreen)
    readonly property bool placed: current !== null
    readonly property var screen: current ? current.screen : null
    readonly property var rest: current ? Placement.place(current.spot, current.screen, pillWidth, pillHeight) : { "x": 0, "y": 0 }

    // Where the pill would rest if it had another width.
    function restFor(width) {
        return current ? Placement.place(current.spot, current.screen, width, pillHeight) : { "x": 0, "y": 0 };
    }

    readonly property bool inTopHalf: !screen || rest.y + pillHeight / 2 <= screen.y + screen.height / 2

    // Set once the copy that follows the pointer is on screen. It must not move before the
    // original can be hidden, or there would be two pills.
    property bool copyReady: true
    property string phase: ""
    readonly property bool lifted: phase !== ""
    property real dragX: 0
    property real dragY: 0
    property point grabOffset: Qt.point(0, 0)
    property point pointer: Qt.point(0, 0)
    property bool pointerMoved: false
    property var landingSpot: null
    // Where the bubble has room while the pill is being moved.
    readonly property string dragSide: {
        if (!lifted || bubbleRoom <= 0)
            return "";

        const at = Placement.nearestScreen(screens, dragX + pillWidth / 2, dragY + pillHeight / 2);
        return at ? Placement.bubbleSide({ "x": dragX, "y": dragY, "width": pillWidth, "height": pillHeight }, bubbleRoom, 0, at, preferredSide) : "";
    }

    function lift(globalPoint) {
        if (!placed || lifted)
            return ;

        grabOffset = Qt.point(globalPoint.x - rest.x, globalPoint.y - rest.y);
        dragX = rest.x;
        dragY = rest.y;
        pointerMoved = false;
        stillTimer.restart();
        phase = "dragging";
    }

    function dragTo(globalPoint) {
        pointer = globalPoint;
        pointerMoved = true;
        stillTimer.restart();
    }

    function applyPointer() {
        if (!pointerMoved)
            return ;

        pointerMoved = false;
        const at = Placement.follow(pointer.x - grabOffset.x, pointer.y - grabOffset.y, pillWidth, pillHeight, screens);
        if (!at)
            return ;

        dragX = at.x;
        dragY = at.y;
    }

    function drop() {
        if (phase !== "dragging")
            return ;

        applyPointer();
        landingSpot = Placement.settle(dragX, dragY, pillWidth, pillHeight, screens);
        glideTo(landingSpot ? landingSpot : rest);
    }

    // The grab was taken away (for example by the lock screen): back to where it was.
    function cancel() {
        if (phase !== "dragging")
            return ;

        landingSpot = null;
        glideTo(rest);
    }

    function glideTo(target) {
        phase = "settling";
        glideX.to = target.x;
        glideY.to = target.y;
        glide.restart();
    }

    function land() {
        if (phase !== "settling")
            return ;

        phase = "landing";
        landingTimer.restart();
        if (landingSpot)
            choose(landingSpot);
        landingSpot = null;
    }

    // The resting window has drawn the pill in its new place, so the copy can go.
    function landed() {
        if (phase !== "landing")
            return ;

        landingTimer.stop();
        phase = "";
    }

    function choose(place) {
        positionChosen(Placement.serialize(Placement.remember(saved, place.screen.name, place.spot)));
    }

    // Puts the pill over a point, as close as it fits on that screen.
    function putAt(centreX, centreY) {
        const place = Placement.settle(centreX - pillWidth / 2, centreY - pillHeight / 2, pillWidth, pillHeight, screens);
        if (place)
            choose(place);
    }

    // Lets go by itself if the release got lost, so the island can't stay picked up.
    property Timer stillTimer: Timer {
        interval: 8000
        onTriggered: mover.drop()
    }

    property FrameAnimation frame: FrameAnimation {
        running: mover.phase === "dragging" && mover.copyReady
        onTriggered: mover.applyPointer()
    }

    property ParallelAnimation glide: ParallelAnimation {
        NumberAnimation {
            id: glideX

            target: mover
            property: "dragX"
            duration: Kirigami.Units.shortDuration
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            id: glideY

            target: mover
            property: "dragY"
            duration: Kirigami.Units.shortDuration
            easing.type: Easing.OutCubic
        }

        onFinished: mover.land()
    }

    // Only needed if the resting window never draws, for example on a screen that just went away.
    property Timer landingTimer: Timer {
        interval: 200
        onTriggered: mover.landed()
    }
}
