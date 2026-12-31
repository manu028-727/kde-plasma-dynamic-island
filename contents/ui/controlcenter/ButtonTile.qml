import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../theme"

// A tile that is one big button: a symbol in a circle, a title and a few words. The circle
// lights up while the thing it stands for is on. Large, it may have more buttons below that.
MouseArea {
    id: tile

    required property var app
    property string glyph: ""
    property string title: ""
    // For a tile that has no room for the whole title or subtitle.
    property string titleShort: ""
    property string subtitleShort: ""
    // What it is, for a screen reader, where the title only says how it is: "Connected".
    property string kind: ""
    // A click switches it on and off.
    property bool toggles: false
    property string subtitle: ""
    // Only where there is room, and in the tooltip.
    property string detail: ""
    property bool active: false
    property bool available: true
    property color accent: Theme.accent
    // A ring around the symbol, from 0 to 1, or -1 for none.
    property real progress: -1
    // Small buttons for the corner: { glyph, text, run }
    property var actions: []
    // For the menu of a right click, where that is more than the buttons.
    property var menuActions: actions
    // Buttons for a row or two of their own, see ChoiceGrid.qml.
    property var choices: []
    // A number on the symbol, while there is only that.
    property int badge: 0
    // What a click on the symbol does, if that is something else: { text, run }. Not while the
    // symbol is all there is.
    property var symbolAction: null

    readonly property bool symbolOnly: width < Theme.px(92) || height < Theme.px(36) || height < Theme.px(54) && width < Theme.px(140)
    readonly property bool wide: !symbolOnly && width >= Theme.px(140)
    readonly property bool large: wide && height >= Theme.px(100)
    readonly property bool choosing: wide && height >= Theme.px(90) && choices.length > 0
    // The text is next to the symbol, not below it.
    readonly property bool beside: wide && (!large || choosing)
    readonly property int circleSize: symbolOnly ? Math.max(Theme.px(24), Math.min(Theme.px(40), width - Theme.px(10), height - Theme.px(10))) : beside ? Math.min(Theme.px(34), height - Theme.px(12)) : large ? Theme.px(40) : Theme.px(34)
    readonly property int edge: beside && !choosing ? Math.min(Theme.tilePadding, (height - circleSize) / 2) : choosing && !large ? Theme.px(10) : Theme.tilePadding

    signal triggered()

    hoverEnabled: true
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: kind.length > 0 && kind !== title ? kind + ": " + title : title
    Accessible.description: [subtitle, detail].filter((text) => text.length > 0).join(". ")
    Accessible.checkable: toggles
    Accessible.checked: toggles && active
    Accessible.onPressAction: triggered()
    Keys.onSpacePressed: triggered()
    Keys.onReturnPressed: triggered()
    Keys.onEnterPressed: triggered()
    onClicked: triggered()

    TileHighlight {
        id: highlight

        area: tile
    }

    // It is on.
    Rectangle {
        anchors.fill: parent
        radius: highlight.radius
        color: Qt.alpha(tile.accent, 0.1)
        opacity: tile.toggles && tile.active ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    Rectangle {
        id: circle

        x: tile.symbolOnly ? (tile.width - width) / 2 : tile.edge
        y: tile.symbolOnly || tile.beside && !tile.choosing ? (tile.height - height) / 2 : tile.edge
        width: tile.circleSize
        height: width
        radius: width / 2
        color: tile.progress >= 0 ? "transparent" : tile.active ? tile.accent : Theme.raised
        opacity: tile.available ? 1 : 0.5

        Behavior on color {
            ColorAnimation {
                duration: Theme.quickDuration
            }
        }

        Ring {
            anchors.fill: parent
            visible: tile.progress >= 0
            thickness: Theme.px(3)
            value: tile.progress
            color: tile.accent
        }

        Glyph {
            anchors.centerIn: parent
            name: tile.glyph
            size: Math.round(circle.width * 0.52)
            color: tile.progress >= 0 ? tile.accent : tile.active ? Theme.ink : Theme.textSoft
        }

        SymbolButton {
            id: symbol

            action: tile.symbolOnly ? null : tile.symbolAction
        }
    }

    Rectangle {
        visible: tile.symbolOnly && tile.badge > 0
        x: circle.x + circle.width - width * 0.6
        y: circle.y - Theme.px(3)
        width: Math.max(Theme.px(17), number.implicitWidth + Theme.px(9))
        height: Theme.px(17)
        radius: height / 2
        color: Theme.text

        PlasmaLabel {
            id: number

            anchors.centerIn: parent
            text: tile.badge
            Accessible.ignored: true
            color: Theme.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.Bold
        }
    }

    Column {
        visible: !tile.symbolOnly
        x: tile.beside ? circle.x + circle.width + Theme.px(10) : Theme.tilePadding
        y: tile.beside ? circle.y + (circle.height - height) / 2 : tile.height - height - Theme.tilePadding + Theme.px(2)
        width: tile.width - x - (tile.beside && corner.visible ? corner.width + Theme.px(14) : tile.large ? Theme.tilePadding : Theme.px(5))

        Caption {
            width: parent.width
            words: tile.title
            shortWords: tile.titleShort
            color: Theme.text
            font.pixelSize: tile.large && !tile.beside ? Theme.fontTitle : Theme.fontBody
            font.weight: Font.DemiBold
        }

        Caption {
            width: parent.width
            visible: text.length > 0 && tile.height >= Theme.line(31) + Theme.px(4)
            words: tile.subtitle
            shortWords: tile.subtitleShort
            color: Theme.textMuted
            font.pixelSize: tile.large && !tile.beside ? Theme.fontBody : Theme.fontSmall
        }

        Caption {
            width: parent.width
            visible: tile.large && !tile.beside && text.length > 0
            words: tile.detail.split("\n")[0]
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }

    TileActions {
        id: corner

        anchors.right: parent.right
        anchors.rightMargin: Theme.px(8)
        y: tile.beside ? circle.y + (circle.height - height) / 2 : Theme.px(8)
        // Next to the text, only where there is room for both. They are in the menu as well.
        visible: (tile.large && !tile.beside || tile.wide && tile.width >= Theme.px(196)) && tile.actions.length > 0
        actions: tile.large ? tile.actions : tile.actions.slice(0, 1)
    }

    Loader {
        x: tile.edge
        y: circle.y + circle.height + Theme.px(8)
        width: tile.width - 2 * x
        height: tile.height - y - tile.edge
        active: tile.choosing
        enabled: tile.enabled
        sourceComponent: ChoiceGrid {
            choices: tile.choices
        }
    }

    QQC2.ToolTip {
        id: toolTip

        visible: tile.enabled && !symbol.containsMouse && (tile.containsMouse || tile.activeFocus && highlight.byKeyboard) && !tile.large
        delay: 500
        text: [tile.title, tile.subtitle, tile.detail].filter((line) => line.length > 0).join("\n")
        contentItem: PlasmaLabel {
            text: toolTip.text
            textFormat: Text.PlainText
            color: toolTip.palette.toolTipText
            wrapMode: Text.Wrap
        }
    }
}
