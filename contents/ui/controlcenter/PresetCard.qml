import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// One preset in the tray of the edit mode. A click shows it in the grid. Those that somebody has
// saved can be renamed, replaced and removed.
MouseArea {
    id: card

    required property var app
    // { name, tiles, own }, where own is its place among the saved ones, or -1.
    property var preset: null
    property bool chosen: false
    readonly property var layout: app.layout
    readonly property bool own: (preset?.own ?? -1) >= 0
    readonly property bool naming: own && layout.naming === preset.own
    property bool byKeyboard: true

    signal wanted()

    function openMenu() {
        if (own)
            menu.popup();

    }

    function rename() {
        layout.naming = preset.own;
    }

    // Only once, or what has just been typed would be selected again.
    function startNaming() {
        if (!naming || input.activeFocus)
            return ;

        input.text = preset.name;
        input.forceActiveFocus();
        input.selectAll();
    }

    onNamingChanged: startNaming()
    // Saved just now: it is made with its name selected.
    Component.onCompleted: {
        if (naming)
            Qt.callLater(startNaming);

    }

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: preset?.name ?? ""
    Accessible.description: own ? i18n("Preset. F2 renames it, Delete removes it.") : i18n("Preset")
    Accessible.checkable: true
    Accessible.checked: chosen
    Accessible.onPressAction: wanted()
    Keys.onSpacePressed: wanted()
    Keys.onReturnPressed: wanted()
    Keys.onEnterPressed: wanted()
    Keys.onMenuPressed: openMenu()
    Keys.onDeletePressed: {
        if (own)
            layout.removePreset(preset.own);

    }
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_F2 && own) {
            rename();
            event.accepted = true;
        }
    }
    onPressed: {
        byKeyboard = false;
        forceActiveFocus();
    }
    onClicked: (mouse) => mouse.button === Qt.RightButton ? openMenu() : wanted()
    onDoubleClicked: {
        if (own)
            rename();

    }
    onFocusChanged: {
        if (!focus)
            byKeyboard = true;

    }

    HoverHandler {
        id: hover
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusRow
        color: card.chosen ? Qt.tint(Theme.raised, Qt.alpha(Theme.accent, 0.16)) : card.pressed ? Theme.raisedPressed : hover.hovered ? Theme.raisedHover : Theme.raised
        border.color: card.chosen || card.activeFocus && card.byKeyboard ? Theme.accent : "transparent"
        border.width: card.activeFocus && card.byKeyboard ? 2 : 1

        Behavior on color {
            ColorAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    MiniMap {
        anchors.top: parent.top
        anchors.bottom: label.top
        anchors.topMargin: Theme.px(7)
        anchors.bottomMargin: Theme.px(4)
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.px(46)
        tiles: card.preset?.tiles ?? []
        color: card.chosen ? Theme.accent : Theme.textMuted
    }

    PlasmaLabel {
        id: label

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.px(6)
        opacity: card.naming ? 0 : 1
        Accessible.ignored: true
        text: card.preset?.name ?? ""
        textFormat: Text.PlainText
        color: card.chosen ? Theme.text : Theme.textSoft
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        maximumLineCount: 1
    }

    // Its new name. Enter and a click beside it keep it, Esc doesn't.
    Rectangle {
        visible: card.naming
        anchors.fill: label
        anchors.margins: -Theme.px(3)
        radius: Theme.px(6)
        color: Theme.island
        border.color: Theme.accent
        border.width: 1

        TextInput {
            id: input

            function finish(keep) {
                if (!card.naming)
                    return ;

                const at = card.preset.own;
                card.layout.naming = -1;
                if (keep)
                    card.layout.renamePreset(at, text);

                card.forceActiveFocus();
            }

            anchors.fill: parent
            anchors.leftMargin: Theme.px(5)
            anchors.rightMargin: Theme.px(5)
            clip: true
            selectByMouse: true
            maximumLength: 40
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.ink
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Theme.fontSmall
            Accessible.role: Accessible.EditableText
            Accessible.name: i18n("Name of the preset")
            Keys.onReturnPressed: finish(true)
            Keys.onEnterPressed: finish(true)
            Keys.onEscapePressed: finish(false)
            Keys.onDeletePressed: (event) => event.accepted = cursorPosition === length && selectedText.length === 0
            onActiveFocusChanged: {
                if (!activeFocus && Window.active)
                    finish(true);

            }
        }
    }

    IslandButton {
        visible: card.own && !card.naming && (hover.hovered || menu.visible)
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.px(3)
        size: Theme.px(22)
        glyph: "more"
        tooltipText: i18n("Rename, replace or remove it")
        activeFocusOnTab: false
        onClicked: card.openMenu()
    }

    QQC2.ToolTip.visible: hover.hovered && !naming && !menu.visible && label.truncated
    QQC2.ToolTip.text: preset?.name ?? ""
    QQC2.ToolTip.delay: 500

    QQC2.Menu {
        id: menu

        onAboutToShow: card.app.island.menuOpen = true
        onAboutToHide: card.app.island.menuOpen = false

        PlasmaMenuItem {
            text: i18n("Rename")
            icon.name: "edit-rename"
            onTriggered: card.rename()
        }

        PlasmaMenuItem {
            text: i18n("Replace with the tiles above")
            icon.name: "document-save"
            enabled: !card.chosen
            onTriggered: card.layout.replacePreset(card.preset.own)
        }

        QQC2.MenuSeparator {
        }

        PlasmaMenuItem {
            text: i18n("Remove")
            icon.name: "edit-delete"
            onTriggered: card.layout.removePreset(card.preset.own)
        }
    }
}
