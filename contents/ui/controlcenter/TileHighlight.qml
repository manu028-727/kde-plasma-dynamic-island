import QtQuick
import "../theme"

// Lights a whole tile up under the pointer, and outlines it for the keyboard.
Rectangle {
    id: highlight

    required property MouseArea area
    // The focus ring is for the keyboard; a click doesn't need one.
    property bool byKeyboard: true

    anchors.fill: parent
    radius: Math.min(Theme.radiusTile, height / 2, width / 2)
    color: area.pressed ? Theme.tilePressed : Theme.tileHover
    opacity: area.containsMouse || border.width > 0 ? 1 : 0
    border.color: Theme.accent
    border.width: area.activeFocus && byKeyboard ? 2 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.quickDuration
        }
    }

    Connections {
        function onPressed() {
            highlight.byKeyboard = false;
            highlight.area.forceActiveFocus();
        }

        // Not when only the view changes: it comes back with the same one in focus.
        function onFocusChanged() {
            if (!highlight.area.focus)
                highlight.byKeyboard = true;

        }

        target: highlight.area
    }
}
