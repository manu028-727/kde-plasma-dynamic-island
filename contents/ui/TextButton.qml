import QtQuick
import "theme"

// A button with a word or two on it.
Rectangle {
    id: button

    property string text: ""
    property string glyph: ""
    // Reached with the Tab key, not with a click.
    readonly property bool focusedByKeyboard: activeFocus && mouse.byKeyboard
    // White: the one thing most likely wanted here.
    property bool emphasized: false
    // What it opens is open.
    property bool chosen: false

    // Of the text alone.
    readonly property real wordWidth: label.naturalWidth

    signal clicked()

    implicitWidth: label.naturalWidth + Theme.px(28) + (glyph.length > 0 ? Theme.px(20) : 0)
    implicitHeight: Theme.buttonHeight
    radius: height / 2
    color: emphasized ? mouse.pressed ? Theme.textMuted : mouse.containsMouse ? Theme.textSoft : Theme.text : mouse.pressed ? Theme.raisedPressed : mouse.containsMouse ? Theme.raisedHover : chosen ? Theme.raisedPressed : Theme.raised
    border.color: Theme.accent
    border.width: focusedByKeyboard ? 2 : 0
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    onFocusChanged: {
        if (!focus)
            mouse.byKeyboard = true;

    }

    Glyph {
        visible: button.glyph.length > 0
        x: Theme.px(12)
        anchors.verticalCenter: parent.verticalCenter
        name: button.glyph
        size: Theme.px(15)
        color: button.emphasized ? Theme.ink : Theme.text
    }

    Caption {
        id: label

        anchors.fill: parent
        anchors.leftMargin: Theme.px(10) + (button.glyph.length > 0 ? Theme.px(20) : 0)
        anchors.rightMargin: Theme.px(10)
        words: button.text
        color: button.emphasized ? Theme.ink : Theme.text
        font.pixelSize: Theme.fontBody
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        id: mouse

        property bool byKeyboard: true

        anchors.fill: parent
        hoverEnabled: true
        onPressed: {
            byKeyboard = false;
            button.forceActiveFocus();
        }
        onClicked: button.clicked()
    }
}
