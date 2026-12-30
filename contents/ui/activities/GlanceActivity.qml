import QtQuick

// The pill stays black, and shows what has been chosen only while the pointer is on it. It is an
// activity of its own, so that the pill grows and shrinks as with any other.
IdleActivity {
    id: glance

    // Not while the pointer only passes, and not gone at once when it slips off.
    property bool looking: false
    readonly property bool pointed: app.pointedAt && app.settings.idleMode === "hover"

    key: "glance"
    black: false
    active: looking
    priority: 1
    onPointedChanged: wait.restart()

    readonly property Timer wait: Timer {
        interval: glance.pointed ? 120 : 500
        onTriggered: glance.looking = glance.pointed
    }
}
