import QtQuick
import "../theme"

// A mouse area that can push a notification aside. Without one, it is only a mouse area.
MouseArea {
    id: area

    required property var app
    readonly property var island: app.island
    readonly property var provider: app.activities.providerByKey(island.open ? island.view : island.pillKey)
    property bool canSwipe: true
    readonly property bool dismissable: canSwipe && (provider?.dismissable ?? false)
    readonly property int slop: 8
    // A swipe has to go this far.
    readonly property real enough: Math.min(110, width * 0.4)

    property point pressPoint: Qt.point(0, 0)
    property bool swiping: false
    // Letting go of a swipe is not a click.
    property bool swiped: false
    // Until it is back or gone.
    property bool underway: false

    // Its window has closed in the meantime. The next message would come in pushed aside.
    Component.onDestruction: {
        if (underway)
            island.swipe = 0;

    }

    // Returns whether the movement is a swipe, which is then followed.
    function follow(mouse) {
        const dx = mouse.x - pressPoint.x;
        const dy = mouse.y - pressPoint.y;
        if (!swiping && dismissable && Math.abs(dx) > slop && Math.abs(dx) > 1.5 * Math.abs(dy)) {
            swiping = true;
            swiped = true;
            underway = true;
            back.stop();
        }
        if (swiping)
            island.swipe = dx;
        return swiping;
    }

    function finishSwipe() {
        if (!swiping)
            return ;

        if (Math.abs(island.swipe) >= enough) {
            away.to = island.swipe > 0 ? width : -width;
            away.restart();
        } else {
            back.restart();
        }
        swiping = false;
    }

    preventStealing: true
    onPressed: (mouse) => {
        pressPoint = Qt.point(mouse.x, mouse.y);
        swiping = false;
        swiped = false;
    }
    onPositionChanged: (mouse) => {
        if (mouse.buttons & Qt.LeftButton)
            follow(mouse);

    }
    onReleased: finishSwipe()
    onCanceled: finishSwipe()

    NumberAnimation {
        id: back

        target: area.island
        property: "swipe"
        to: 0
        duration: Theme.fadeInDuration
        easing.type: Easing.OutCubic
        onFinished: area.underway = false
    }

    NumberAnimation {
        id: away

        target: area.island
        property: "swipe"
        duration: Theme.quickDuration
        easing.type: Easing.OutCubic
        onFinished: {
            area.underway = false;
            area.provider?.dismiss();
            area.island.settleSwipe();
        }
    }
}
