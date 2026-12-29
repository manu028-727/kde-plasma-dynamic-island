import QtQuick

// The window of something that stays where it is: the closed island, or the bubble. It is
// exactly as large as that, so nothing around it loses clicks, and never takes the keyboard.
FloatingWindow {
    id: restingWindow

    // Off while one of the stages draws it instead.
    property bool shown: true
    property rect wantedPlace: Qt.rect(0, 0, 1, 1)
    // Its place and size. While something else is shown instead, they only change once this
    // window is really empty: KWin moves a window at once, but its picture changes a frame later.
    property rect place: Qt.rect(0, 0, 1, 1)
    property bool empty: false

    onWantedPlaceChanged: takePlace()
    onShownChanged: {
        empty = false;
        if (shown)
            takePlace();
        else
            requestDrawn();
    }
    onDrawn: {
        empty = !shown;
        takePlace();
    }

    function takePlace() {
        if (shown || empty)
            place = wantedPlace;

    }

    targetX: place.x
    targetY: place.y
}
