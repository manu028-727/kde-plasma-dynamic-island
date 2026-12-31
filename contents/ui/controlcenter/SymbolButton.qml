import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../TextUtils.js" as TextUtils
import "../theme"

// The symbol of a tile as a button of its own, for example to switch Wi-Fi on and off, while a click
// beside it opens the list. It lies over the symbol.
MouseArea {
    id: button

    // { text, run, on }, or null if the symbol is only a symbol.
    property var action: null
    property bool byKeyboard: true

    anchors.fill: parent
    anchors.margins: -Theme.px(3)
    visible: action !== null
    // As round as it looks. The middle of a small tile is already in the corner of its square.
    containmentMask: QtObject {
        function contains(point: point) : bool {
            return Math.hypot(point.x - button.width / 2, point.y - button.height / 2) <= button.width / 2;
        }
    }
    hoverEnabled: true
    activeFocusOnTab: visible
    Accessible.role: Accessible.Button
    Accessible.name: action?.text ?? ""
    Accessible.onPressAction: action.run()
    Keys.onSpacePressed: action.run()
    Keys.onReturnPressed: action.run()
    Keys.onEnterPressed: action.run()
    onPressed: {
        byKeyboard = false;
        forceActiveFocus();
    }
    onClicked: action.run()
    onFocusChanged: {
        if (!focus)
            byKeyboard = true;

    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Qt.alpha(Theme.text, button.pressed ? 0.24 : button.containsMouse ? 0.13 : 0)
        border.color: Theme.accent
        border.width: button.activeFocus && button.byKeyboard ? 2 : 0

        Behavior on color {
            ColorAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    QQC2.ToolTip.visible: (containsMouse || activeFocus && byKeyboard) && action !== null
    QQC2.ToolTip.text: TextUtils.literal(action?.text)
    QQC2.ToolTip.delay: 500
}
