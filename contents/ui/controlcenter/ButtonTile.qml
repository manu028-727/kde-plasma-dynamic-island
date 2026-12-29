import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../theme"

// A tile that is one big button: a symbol in a circle, a title and a few words. The circle
// lights up while the thing it stands for is on.
MouseArea {
    id: tile

    required property var app
    property string glyph: ""
    property string title: ""
    // What it is, for a screen reader, where the title only says how it is: "Connected".
    property string kind: ""
    // A click switches it on and off.
    property bool toggles: false
    property string subtitle: ""
    // Only where there is room, and in the tooltip.
    property string detail: ""
    property bool active: false
    property bool available: true
    property color accent: Theme.sea
    // A ring around the symbol, from 0 to 1, or -1 for none.
    property real progress: -1
    // Small buttons for the corner: { glyph, text, run }
    property var actions: []

    readonly property bool symbolOnly: width < Theme.px(92) || height < Theme.px(54)
    readonly property bool wide: !symbolOnly && width >= Theme.px(140)
    readonly property bool large: wide && height >= Theme.px(100)
    readonly property int circleSize: symbolOnly ? Math.max(Theme.px(24), Math.min(Theme.px(40), width - Theme.px(10), height - Theme.px(10))) : large ? Theme.px(40) : Theme.px(34)

    signal triggered()

    hoverEnabled: true
    enabled: !app.layout.editing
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

    Rectangle {
        id: circle

        x: tile.symbolOnly ? (tile.width - width) / 2 : Theme.tilePadding
        y: tile.symbolOnly || tile.wide && !tile.large ? (tile.height - height) / 2 : Theme.tilePadding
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
    }

    Column {
        visible: !tile.symbolOnly
        x: tile.wide && !tile.large ? circle.x + circle.width + Theme.px(10) : Theme.tilePadding
        y: tile.wide && !tile.large ? (tile.height - height) / 2 : tile.height - height - Theme.tilePadding + Theme.px(2)
        width: tile.width - x - (tile.wide && !tile.large && corner.visible ? corner.width + Theme.px(14) : Theme.tilePadding)

        PlasmaLabel {
            width: parent.width
            text: tile.title
            textFormat: Text.PlainText
            Accessible.ignored: true
            color: Theme.text
            font.pixelSize: tile.large ? Theme.fontTitle : Theme.fontBody
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: tile.subtitle
            textFormat: Text.PlainText
            Accessible.ignored: true
            color: Theme.textMuted
            font.pixelSize: tile.large ? Theme.fontBody : Theme.fontSmall
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: tile.large && text.length > 0
            text: tile.detail.split("\n")[0]
            textFormat: Text.PlainText
            Accessible.ignored: true
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    TileActions {
        id: corner

        anchors.right: parent.right
        anchors.rightMargin: Theme.px(8)
        y: tile.large ? Theme.px(8) : (tile.height - height) / 2
        visible: tile.large && tile.actions.length > 0
        actions: tile.actions
    }

    QQC2.ToolTip {
        id: toolTip

        visible: tile.enabled && (tile.containsMouse || tile.activeFocus && highlight.byKeyboard) && !tile.large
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
