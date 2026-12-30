import QtQuick
import ".."
import "../theme"

// A tile with a heading and rows below it. Without room for a row, it is a button like the other
// tiles, with a number on its symbol if there is something to count.
Item {
    id: tile

    required property var app
    property string glyph: ""
    property string title: ""
    property string status: ""
    // For a tile that has no room for all of it.
    property string titleShort: ""
    property string statusShort: ""
    property bool active: false
    property color accent: Theme.accent
    property int count: 0
    // The number on the symbol, while there is only that.
    property int badge: count
    property var actions: []
    // What to say instead of rows.
    property string emptyText: ""
    property int rowHeight: Theme.px(44)
    readonly property int rowGap: Theme.px(4)
    readonly property int headerHeight: Theme.px(34)
    // How many rows fit, leaving a line for "more" if they don't all.
    readonly property int capacity: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + Theme.px(4) - (count > fitting ? Theme.px(14) : 0)) / (rowHeight + rowGap)))
    readonly property int fitting: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + Theme.px(4)) / (rowHeight + rowGap)))
    readonly property bool full: width >= Theme.px(140) && height >= Theme.px(100)
    // The heading has little room, so everything around it takes less.
    readonly property bool tight: width < Theme.px(190)
    default property alias rows: list.data
    // Which of them is the first one shown, when there are more than fit.
    property int first: 0
    readonly property int remaining: count - first - capacity

    // The rows to show out of these.
    function pageOf(all) {
        return all.slice(first, first + capacity);
    }

    // The rows, and what is in the list by names that stay the same, so that they can move.
    property alias repeater: motion.rows
    property alias ids: motion.ids
    readonly property alias motion: motion

    RowMotion {
        id: motion

        first: tile.first
        capacity: tile.capacity
        pitch: tile.rowHeight + tile.rowGap
    }

    onCountChanged: {
        if (first >= count)
            first = 0;

        tellRows();
    }
    onCapacityChanged: first = 0

    // Which one it is, in ModuleRegistry.js.
    property string moduleId: ""
    // It is a view of its own, opened from its small tile, and there is a way back.
    property bool opened: false

    onOpenedChanged: tellRows()

    // The view is as high as its rows.
    function tellRows() {
        if (opened)
            app.listRows = count;

    }

    function openList() {
        app.showList(moduleId);
    }

    // Without room for its rows, all of it is a button.
    signal smallClicked()

    Accessible.role: Accessible.Grouping
    Accessible.name: title
    Accessible.description: status
    Accessible.ignored: !full

    Loader {
        anchors.fill: parent
        active: !tile.full
        sourceComponent: ButtonTile {
            app: tile.app
            glyph: tile.glyph
            title: tile.title
            titleShort: tile.titleShort
            subtitle: tile.status
            subtitleShort: tile.statusShort
            active: tile.active
            accent: tile.accent
            badge: tile.badge
            actions: tile.actions
            onTriggered: tile.smallClicked()
        }
    }

    IslandButton {
        visible: tile.opened
        x: Theme.px(8)
        anchors.verticalCenter: circle.verticalCenter
        glyph: "back"
        bare: true
        tooltipText: i18n("Back")
        onClicked: tile.app.island.goBack()
    }

    Rectangle {
        id: circle

        visible: tile.full
        x: tile.tight ? Theme.px(8) : Theme.tilePadding + (tile.opened ? Theme.px(38) : 0)
        y: Theme.tilePadding + (tile.headerHeight - height) / 2
        width: tile.tight ? Theme.px(28) : tile.headerHeight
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

    Column {
        visible: tile.full
        anchors.left: circle.right
        anchors.leftMargin: Theme.px(tile.tight ? 8 : 10)
        anchors.right: corner.left
        anchors.rightMargin: Theme.px(tile.tight ? 4 : 8)
        anchors.verticalCenter: circle.verticalCenter

        Caption {
            width: parent.width
            words: tile.title
            shortWords: tile.titleShort
            Accessible.ignored: false
            color: Theme.text
            font.pixelSize: Theme.fontPill
            font.weight: Font.DemiBold
        }

        Caption {
            width: parent.width
            visible: text.length > 0
            words: tile.status
            shortWords: tile.statusShort
            Accessible.ignored: false
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }

    TileActions {
        id: corner

        anchors.right: parent.right
        anchors.rightMargin: Theme.px(tile.tight ? 6 : 8)
        anchors.verticalCenter: circle.verticalCenter
        visible: tile.full
        actions: tile.tight ? tile.actions.slice(0, 1) : tile.actions
    }

    Column {
        id: list

        visible: tile.full && tile.count > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: Theme.px(6)
        anchors.rightMargin: Theme.px(6)
        anchors.topMargin: Theme.tilePadding + tile.headerHeight + Theme.px(8)
        spacing: tile.rowGap
    }

    MouseArea {
        id: more

        visible: tile.full && tile.count > tile.capacity
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(6)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.px(2)
        width: moreLabel.implicitWidth + Theme.px(12)
        height: Theme.px(18)
        hoverEnabled: true
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: moreLabel.text
        Accessible.onPressAction: turn()
        Keys.onSpacePressed: turn()
        Keys.onReturnPressed: turn()
        Keys.onEnterPressed: turn()
        onClicked: turn()

        function turn() {
            tile.first = tile.remaining > 0 ? tile.first + tile.capacity : 0;
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: more.pressed ? Theme.raised : more.containsMouse ? Theme.tilePressed : "transparent"
            border.color: Theme.accent
            border.width: more.activeFocus && !more.containsMouse ? 2 : 0
        }

        PlasmaLabel {
            id: moreLabel

            anchors.centerIn: parent
            text: tile.remaining > 0 ? i18n("+%1 more", tile.remaining) : i18n("Back to the first")
            color: more.containsMouse ? Theme.textSoft : Theme.textMuted
            font.pixelSize: Theme.fontSmall
            Accessible.ignored: true
        }
    }

    PlasmaLabel {
        visible: tile.full && opacity > 0
        opacity: tile.count === 0 ? 1 : 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: circle.bottom
        anchors.bottom: parent.bottom
        anchors.margins: Theme.tilePadding
        text: tile.emptyText
        color: Theme.textFaint

        Behavior on opacity {
            NumberAnimation {
                duration: tile.count === 0 ? Theme.fadeInDuration : 0
            }
        }

        font.pixelSize: Theme.fontBody
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
    }
}
