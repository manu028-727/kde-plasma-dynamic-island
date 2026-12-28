import QtQuick
import ".."
import "../theme"

// A tile with a heading and rows below it. Small, it is only the symbol, with a number if
// there is something to count.
Item {
    id: tile

    property string glyph: ""
    property string title: ""
    property string status: ""
    property bool active: false
    property color accent: Theme.sea
    property int count: 0
    property var actions: []
    // What to say instead of rows.
    property string emptyText: ""
    property int rowHeight: Theme.px(44)
    readonly property int rowGap: Theme.px(4)
    readonly property int headerHeight: Theme.px(34)
    // How many rows fit, leaving a line for "more" if they don't all.
    readonly property int capacity: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + Theme.px(4) - (count > fitting ? Theme.px(14) : 0)) / (rowHeight + rowGap)))
    readonly property int fitting: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + Theme.px(4)) / (rowHeight + rowGap)))
    readonly property bool symbolOnly: width < Theme.px(140) || height < Theme.px(100)
    default property alias rows: list.data

    Rectangle {
        id: circle

        x: tile.symbolOnly ? (tile.width - width) / 2 : Theme.tilePadding
        y: tile.symbolOnly ? (tile.height - height) / 2 : Theme.tilePadding
        width: tile.symbolOnly ? Math.max(Theme.px(24), Math.min(Theme.px(40), tile.width - Theme.px(10), tile.height - Theme.px(10))) : tile.headerHeight
        height: width
        radius: width / 2
        color: tile.active ? tile.accent : Theme.raised

        Glyph {
            anchors.centerIn: parent
            name: tile.glyph
            size: Math.round(parent.width * 0.54)
            color: tile.active ? Theme.ink : Theme.textSoft
        }
    }

    Rectangle {
        visible: tile.symbolOnly && tile.count > 0
        x: circle.x + circle.width - width * 0.6
        y: circle.y - Theme.px(3)
        width: Math.max(Theme.px(17), number.implicitWidth + Theme.px(9))
        height: Theme.px(17)
        radius: height / 2
        color: Theme.text

        PlasmaLabel {
            id: number

            anchors.centerIn: parent
            text: tile.count
            color: Theme.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.Bold
        }
    }

    Column {
        visible: !tile.symbolOnly
        anchors.left: circle.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: corner.left
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: circle.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: tile.title
            color: Theme.text
            font.pixelSize: Theme.fontPill
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: tile.status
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
        anchors.verticalCenter: circle.verticalCenter
        visible: !tile.symbolOnly
        actions: tile.width >= Theme.px(190) ? tile.actions : tile.actions.slice(0, 1)
    }

    Column {
        id: list

        visible: !tile.symbolOnly && tile.count > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: circle.bottom
        anchors.leftMargin: Theme.px(6)
        anchors.rightMargin: Theme.px(6)
        anchors.topMargin: Theme.px(8)
        spacing: tile.rowGap
    }

    PlasmaLabel {
        visible: !tile.symbolOnly && tile.count > tile.capacity
        anchors.right: parent.right
        anchors.rightMargin: Theme.tilePadding
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.px(6)
        text: i18n("+%1 more", tile.count - tile.capacity)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    PlasmaLabel {
        visible: !tile.symbolOnly && tile.count === 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: circle.bottom
        anchors.bottom: parent.bottom
        anchors.margins: Theme.tilePadding
        text: tile.emptyText
        color: Theme.textFaint
        font.pixelSize: Theme.fontBody
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
    }
}
