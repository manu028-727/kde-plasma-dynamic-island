import QtQuick
import ".."
import "../theme"

// What can be done while the tiles are edited, below them.
Item {
    id: bar

    required property var app
    readonly property ControlLayout layout: app.layout
    readonly property bool focusInside: undoButton.activeFocus || addButton.activeFocus || presetsButton.activeFocus || doneButton.activeFocus

    signal done(bool byKeyboard)
    signal focused(string name, bool focused)

    readonly property var buttons: ({
        "undo": undoButton,
        "add": addButton,
        "presets": presetsButton,
        "done": doneButton
    })

    function focusOn(name) {
        const button = buttons[name];
        (button?.enabled ? button : addButton).forceActiveFocus();
    }

    // Back to the tiles, with the keyboard.
    signal wentBack()

    // From its beginning, or from its end.
    function takeFocus(forward = true) {
        const first = undoButton.enabled ? undoButton : addButton;
        (forward ? first : doneButton).forceActiveFocus();
    }

    function toggle(panel) {
        layout.chosenId = "";
        layout.panel = layout.panel === panel ? "" : panel;
    }

    implicitHeight: Theme.buttonHeight

    // Long words, or a large text: then the two in the middle do without their symbols, and share
    // what is left.
    readonly property real room: width - undoButton.width - doneButton.width - 3 * Theme.px(6)
    readonly property real wanted: addButton.implicitWidth + presetsButton.implicitWidth
    readonly property bool tight: width > 0 && addButton.wordWidth + presetsButton.wordWidth + 2 * Theme.px(48) > room

    IslandButton {
        id: undoButton

        size: bar.height
        glyph: "reset"
        enabled: bar.layout.undoable
        tooltipText: i18n("Undo")
        onClicked: bar.layout.undo()
        onActiveFocusChanged: bar.focused("undo", activeFocus)
        // There is nothing left to undo.
        onEnabledChanged: {
            if (!enabled && activeFocus)
                addButton.forceActiveFocus();

        }
        Keys.onBacktabPressed: bar.wentBack()
    }

    Row {
        anchors.left: undoButton.right
        anchors.leftMargin: Theme.px(6)
        height: parent.height
        spacing: Theme.px(6)

        PanelButton {
            id: addButton

            Keys.onBacktabPressed: (event) => {
                event.accepted = !undoButton.enabled;
                if (event.accepted)
                    bar.wentBack();

            }
            panel: "add"
            glyph: bar.tight ? "" : "plus"
            text: i18n("Add tiles")
        }

        PanelButton {
            id: presetsButton

            panel: "presets"
            glyph: bar.tight ? "" : "presets"
            text: i18n("Presets")
        }
    }

    TextButton {
        id: doneButton

        anchors.right: parent.right
        width: Math.max(implicitWidth, Theme.px(76))
        height: parent.height
        emphasized: true
        glyph: "check"
        text: i18n("Done")
        onActiveFocusChanged: bar.focused("done", activeFocus)
        onClicked: bar.done(focusedByKeyboard)
    }

    // Opens something, and closes it again.
    component PanelButton: TextButton {
        id: button

        property string panel: ""

        width: bar.width > 0 ? Math.floor(implicitWidth * Math.min(1, bar.room / bar.wanted)) : implicitWidth
        height: bar.height
        chosen: bar.layout.panel === panel
        Accessible.checkable: true
        Accessible.checked: chosen
        onClicked: bar.toggle(panel)
        onActiveFocusChanged: bar.focused(panel, activeFocus)
    }
}
