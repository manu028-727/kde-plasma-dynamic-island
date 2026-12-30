import QtQuick
import ".."
import "../activities" as Activities
import "../theme"

// One notification in the list, or the newest of several from the same application.
MouseArea {
    id: row

    required property var app
    // { id, name, keys, fresh }, newest first.
    property var entry: nothing
    readonly property var nothing: ({ "id": "", "name": "", "keys": [], "fresh": 0 })
    readonly property var notifications: app.notifications
    readonly property string key: entry.keys[0] ?? ""
    readonly property int count: entry.keys.length
    readonly property int line: notifications.rowOf(key)
    readonly property string title: notifications.title(line)
    readonly property string body: notifications.body(line)
    readonly property bool hasReply: notifications.replyOf(line) !== null
    // How long ago it came, as in a conversation: "now", "5 min", or the time.
    readonly property string age: notifications.ageOf(line, app.clock.now)
    // How much of the text is shown.
    property int lines: 1
    // Something that a click on the row doesn't do.
    readonly property bool hasMore: hasReply || notifications.actions(line).some((action) => action.name.length > 0)

    // There are several, and this shows them all.
    signal unfolded(bool byKeyboard)
    signal dismissed(bool byKeyboard)

    function open(byKeyboard) {
        if (count > 1) {
            unfolded(byKeyboard);
            return ;
        }
        // What is in this row may change on the way.
        const opened = key;
        notifications.touch(opened);
        // Without anything to open, at least the whole text.
        if (!notifications.open(notifications.rowOf(opened)))
            app.lookAt(opened);

    }

    hoverEnabled: true
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.description: [entry.name, body, count > 1 ? i18np("%1 notification", "%1 notifications", count) : "", age, entry.fresh > 0 ? i18nc("a notification", "New") : ""].filter((text) => text.length > 0).map((text) => /[.!?…]$/.test(text) ? text : text + ".").join(" ")
    Accessible.onPressAction: open(true)
    Keys.onSpacePressed: open(true)
    Keys.onReturnPressed: open(true)
    Keys.onEnterPressed: open(true)
    Keys.onDeletePressed: dismissed(true)
    onClicked: open(false)

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusRow
        color: Theme.tileHover
    }

    TileHighlight {
        area: row
        radius: Theme.radiusRow
        color: row.pressed ? Theme.raised : Theme.tilePressed
    }

    Activities.NotificationVisual {
        id: visual

        readonly property var picture: row.app.settings.notificationImagesEnabled ? row.notifications.image(row.line) : null

        x: Theme.px(9)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(30)
        height: Theme.px(30)
        radius: isPicture ? Theme.px(9) : Theme.px(15)
        isPicture: picture !== null
        source: picture ?? row.notifications.appIcon(row.line)
    }

    // New.
    Rectangle {
        visible: row.entry.fresh > 0
        x: visual.x + visual.width - width * 0.75
        y: visual.y - height * 0.25
        width: Theme.px(9)
        height: width
        radius: width / 2
        color: row.notifications.accent(row.line)
        border.color: Theme.tile
        border.width: Theme.px(1.5)
    }

    Column {
        anchors.left: visual.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: end.left
        anchors.rightMargin: Theme.px(4)
        anchors.verticalCenter: parent.verticalCenter

        Row {
            width: parent.width
            spacing: Theme.px(6)

            Caption {
                id: heading

                width: Math.min(naturalWidth, parent.width - (when.visible ? when.implicitWidth + parent.spacing : 0))
                words: row.title
                Accessible.ignored: false
                color: row.notifications.isCritical(row.line) ? Theme.coral : Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: Font.DemiBold
            }

            PlasmaLabel {
                id: when

                // In a narrow tile, who it is from matters more.
                visible: text.length > 0 && (parent.width >= Theme.px(110) || heading.naturalWidth + parent.spacing + implicitWidth <= parent.width)
                anchors.baseline: heading.baseline
                text: row.age
                textFormat: Text.PlainText
                Accessible.ignored: true
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }
        }

        PlasmaLabel {
            width: parent.width
            text: row.body.length > 0 ? row.body.replace(/\s+/g, " ") : row.notifications.appName(row.line)
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
            wrapMode: row.lines > 1 ? Text.Wrap : Text.NoWrap
            maximumLineCount: row.lines
        }
    }

    Row {
        id: end

        anchors.right: parent.right
        anchors.rightMargin: Theme.px(6)
        anchors.verticalCenter: parent.verticalCenter

        // How many there are.
        Rectangle {
            visible: row.count > 1
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, number.implicitWidth + Theme.px(11))
            height: Theme.px(19)
            radius: height / 2
            color: Theme.raised

            PlasmaLabel {
                id: number

                anchors.centerIn: parent
                text: row.count
                color: Theme.textSoft
                font.pixelSize: Theme.fontSmall
                font.weight: Font.Bold
            }
        }

        IslandButton {
            visible: row.count === 1 && row.hasMore
            bare: true
            size: Theme.px(28)
            glyph: row.hasReply ? "message" : "more"
            tooltipText: row.hasReply ? i18n("Reply") : i18n("Show everything")
            Accessible.description: row.title
            enabled: row.enabled
            onClicked: row.app.lookAt(row.key)
        }

        IslandButton {
            id: dismiss

            bare: true
            size: Theme.px(28)
            glyph: "close"
            tooltipText: row.count > 1 ? i18n("Dismiss all") : i18n("Dismiss")
            Accessible.description: row.count > 1 ? row.entry.name : row.title
            enabled: row.enabled && row.notifications.isClosable(row.line)
            onClicked: row.dismissed(focusedByKeyboard)
        }
    }
}
