import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// The row of a Wi-Fi network while it waits for its password. Enter connects, Esc gives up.
Rectangle {
    id: row

    property string title: ""
    property alias text: input.text
    // It could be a password for this network.
    property bool fits: false
    property bool readable: false

    signal accepted()
    signal canceled()

    function takeFocus() {
        input.forceActiveFocus();
        input.cursorPosition = input.length;
    }

    radius: Theme.radiusRow
    color: Theme.raised
    border.color: Theme.accent
    border.width: input.activeFocus ? 1 : 0

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onPressed: input.forceActiveFocus()
    }

    Glyph {
        id: symbol

        x: Theme.px(11)
        anchors.verticalCenter: parent.verticalCenter
        name: "lock"
        size: Theme.px(16)
        color: Theme.textSoft
    }

    TextInput {
        id: input

        anchors.left: symbol.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: buttons.left
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        activeFocusOnTab: true
        selectByMouse: true
        echoMode: row.readable ? TextInput.Normal : TextInput.Password
        // Nothing suggests, corrects or remembers it.
        inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: Theme.ink
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        Accessible.role: Accessible.EditableText
        Accessible.passwordEdit: !row.readable
        Accessible.name: hint.text
        Keys.onReturnPressed: {
            if (row.fits)
                row.accepted();

        }
        Keys.onEnterPressed: {
            if (row.fits)
                row.accepted();

        }
        Keys.onEscapePressed: row.canceled()

        Caption {
            id: hint

            anchors.fill: parent
            visible: input.text.length === 0
            words: i18nc("%1 is a Wi-Fi network", "Password for %1", row.title)
            shortWords: i18n("Password")
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            verticalAlignment: Text.AlignVCenter
        }
    }

    Row {
        id: buttons

        anchors.right: parent.right
        anchors.rightMargin: Theme.px(4)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(2)

        IslandButton {
            size: row.height - Theme.px(8)
            visible: input.length > 0
            bare: true
            glyph: row.readable ? "eye-off" : "eye"
            tooltipText: row.readable ? i18n("Hide the password") : i18n("Show the password")
            onClicked: {
                row.readable = !row.readable;
                input.forceActiveFocus();
            }
        }

        IslandButton {
            size: row.height - Theme.px(8)
            glyph: "check"
            emphasized: row.fits
            enabled: row.fits
            tooltipText: i18n("Connect")
            onClicked: row.accepted()
        }
    }
}
