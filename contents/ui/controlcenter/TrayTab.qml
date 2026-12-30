import QtQuick
import ".."
import "../theme"

// One of the two things that the tray of the edit mode can show.
MouseArea {
    id: tab

    property string text: ""
    property bool chosen: false
    property bool byKeyboard: true

    implicitWidth: label.implicitWidth + Theme.px(20)
    implicitHeight: Math.max(Theme.px(24), Theme.line(15) + Theme.px(8))
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.PageTab
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: chosen
    Accessible.onPressAction: clicked(null)
    Keys.onSpacePressed: clicked(null)
    Keys.onReturnPressed: clicked(null)
    Keys.onEnterPressed: clicked(null)
    onPressed: {
        byKeyboard = false;
        forceActiveFocus();
    }
    onFocusChanged: {
        if (!focus)
            byKeyboard = true;

    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: tab.chosen ? Theme.raisedPressed : tab.containsMouse ? Theme.raised : "transparent"
        border.color: Theme.accent
        border.width: tab.activeFocus && tab.byKeyboard ? 2 : 0

        Behavior on color {
            ColorAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    PlasmaLabel {
        id: label

        anchors.centerIn: parent
        Accessible.ignored: true
        text: tab.text
        color: tab.chosen ? Theme.text : Theme.textMuted
        font.pixelSize: Theme.fontSmall
        font.weight: Font.DemiBold
    }
}
