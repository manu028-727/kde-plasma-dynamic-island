import QtQuick

// KWin rearranges windows some time after the screens or panels have changed. This puts the
// island back shortly afterwards, and once more when things have calmed down. A new panel
// also covers the pill, so then its window is opened again on top.
Timer {
    id: keeper

    required property PillWindow pill
    required property BubbleWindow bubble
    required property StageWindow firstStage
    required property StageWindow secondStage
    // Not while the island is open or being moved.
    property bool mayReopen: true
    property bool again: false
    property bool panelsChanged: false

    function screensMoved() {
        again = true;
        interval = 400;
        restart();
    }

    function panelsMoved() {
        panelsChanged = true;
        screensMoved();
    }

    function reopenPill() {
        if (!panelsChanged || !mayReopen || running)
            return ;

        panelsChanged = false;
        pill.reopen();
        bubble.reopen();
    }

    onMayReopenChanged: Qt.callLater(reopenPill)
    onTriggered: {
        pill.holdPosition();
        bubble.holdPosition();
        firstStage.holdPosition();
        secondStage.holdPosition();
        if (again) {
            again = false;
            interval = 1200;
            restart();
        } else {
            Qt.callLater(reopenPill);
        }
    }
}
