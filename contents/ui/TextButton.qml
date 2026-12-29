import QtQuick
import "theme"

// A button with a word or two on it.
Rectangle {
    id: button

    property string text: ""
    // White: the one thing most likely wanted here.
    property bool emphasized: false

    signal clicked()

    implicitWidth: label.implicitWidth + Theme.px(28)
    implicitHeight: Math.max(Theme.px(30), Theme.line(17) + Theme.px(10))
    radius: height / 2
    color: emphasized ? mouse.pressed ? Theme.textMuted : mouse.containsMouse ? Theme.textSoft : Theme.text : mouse.pressed ? Theme.raisedPressed : mouse.containsMouse ? Theme.raisedHover : Theme.raised
    border.color: Theme.sea
    border.width: activeFocus && mouse.byKeyboard ? 2 : 0
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    onActiveFocusChanged: {
        if (!activeFocus)
            mouse.byKeyboard = true;

    }

    PlasmaLabel {
        id: label

        anchors.fill: parent
        anchors.leftMargin: Theme.px(10)
        anchors.rightMargin: Theme.px(10)
        Accessible.ignored: true
        text: button.text
        textFormat: Text.PlainText
        color: button.emphasized ? Theme.ink : Theme.text
        font.pixelSize: Theme.fontBody
        font.weight: Font.DemiBold
        elide: Text.ElideRight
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
