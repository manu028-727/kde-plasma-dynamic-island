import QtQuick
import QtQuick.Controls as QQC2
import "TextUtils.js" as TextUtils
import "theme"

// A round button with one of the island's symbols.
Item {
    id: button

    property string glyph: ""
    property string tooltipText: ""
    property real size: Theme.px(32)
    // White: the one thing most likely wanted here.
    property bool emphasized: false
    // No background until the pointer is on it.
    property bool bare: false
    // Something it switches on and off.
    property bool checkable: false
    property bool checked: false
    property color checkedColor: Theme.accent
    property color glyphColor: Theme.text
    // Reached with the Tab key, not with a click.
    readonly property bool focusedByKeyboard: activeFocus && mouse.byKeyboard

    signal clicked()

    implicitWidth: size
    implicitHeight: size
    opacity: enabled ? 1 : 0.35
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: tooltipText.length > 0 ? tooltipText : glyph
    Accessible.checkable: checkable
    Accessible.checked: checked
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: {
            if (button.emphasized)
                return mouse.pressed ? Theme.textMuted : mouse.containsMouse ? Theme.textSoft : Theme.text;
            if (mouse.pressed)
                return Theme.raisedPressed;
            if (mouse.containsMouse)
                return Theme.raisedHover;
            return button.bare ? "transparent" : Theme.raised;
        }
        border.color: Theme.accent
        border.width: button.focusedByKeyboard ? 2 : 0

        Behavior on color {
            ColorAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    Glyph {
        anchors.centerIn: parent
        name: button.glyph
        size: Math.round(button.height * 0.54)
        color: button.emphasized ? Theme.ink : !button.checkable ? button.glyphColor : button.checked ? button.checkedColor : Theme.textMuted
    }

    MouseArea {
        id: mouse

        // The focus ring is for the keyboard; a click doesn't need one.
        property bool byKeyboard: true

        anchors.fill: parent
        hoverEnabled: true
        enabled: button.enabled
        onPressed: {
            byKeyboard = false;
            button.forceActiveFocus();
        }
        onClicked: button.clicked()
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.quickDuration
        }
    }

    onFocusChanged: {
        if (!focus)
            mouse.byKeyboard = true;

    }

    QQC2.ToolTip.visible: button.visible && (mouse.containsMouse || button.focusedByKeyboard) && button.tooltipText.length > 0
    QQC2.ToolTip.text: TextUtils.literal(button.tooltipText)
    QQC2.ToolTip.delay: 500
}
