import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// One line to answer a message with. Enter sends it, Esc goes back to the buttons.
Rectangle {
    id: reply

    property alias text: input.text
    property string hint: ""

    signal accepted()
    signal canceled()

    function forceActiveFocus() {
        input.forceActiveFocus();
    }

    implicitHeight: Math.max(Theme.px(30), Theme.line(17) + Theme.px(10))
    radius: height / 2
    color: Theme.raised
    border.color: Theme.accent
    border.width: input.activeFocus ? 1 : 0

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onPressed: input.forceActiveFocus()
    }

    TextInput {
        id: input

        anchors.left: parent.left
        anchors.leftMargin: Theme.px(14)
        anchors.right: sendButton.left
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        activeFocusOnTab: true
        selectByMouse: true
        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: Theme.ink
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        Accessible.role: Accessible.EditableText
        Accessible.name: reply.hint
        Keys.onReturnPressed: reply.accepted()
        Keys.onEnterPressed: reply.accepted()
        Keys.onEscapePressed: reply.canceled()
        // Not for the island, which would dismiss the notification.
        Keys.onDeletePressed: (event) => event.accepted = cursorPosition === length && selectedText.length === 0

        PlasmaLabel {
            anchors.fill: parent
            visible: input.text.length === 0
            text: reply.hint
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
        }
    }

    IslandButton {
        id: sendButton

        anchors.right: parent.right
        anchors.rightMargin: Theme.px(3)
        anchors.verticalCenter: parent.verticalCenter
        size: reply.height - Theme.px(6)
        glyph: "send"
        emphasized: input.text.trim().length > 0
        enabled: emphasized
        tooltipText: i18n("Send")
        onClicked: reply.accepted()
    }
}
