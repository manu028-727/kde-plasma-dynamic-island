import QtQuick
import ".."
import "../system/NotificationRules.js" as Rules
import "../theme"

// The notifications that nobody has dismissed yet, by application. One with several opens to
// show each of them.
ListTile {
    id: tile

    readonly property var notifications: app.notifications
    readonly property var groups: Rules.groups(notifications.kept, notifications.isNew)
    // The application whose notifications are shown, "" for all.
    property string openGroup: ""
    readonly property var inside: groups.find((group) => group.id === openGroup) ?? null
    // What is in each row.
    readonly property var entries: inside ? inside.keys.map((key) => ({
            "id": "",
            "name": inside.name,
            "keys": [key],
            "fresh": isFresh(key) ? 1 : 0
        })) : groups

    function isFresh(key) {
        const one = notifications.entryOf(key);
        return one !== null && notifications.isNew(one);
    }

    function forgetGroup() {
        if (!inside)
            openGroup = "";

    }

    // Rows stay when the list changes, and with them the keyboard. Only what is in them moves up.
    // The last one is gone, though.
    function focusRow(index) {
        const row = list.itemAt(Math.min(index, list.count - 1));
        // A screen reader doesn't notice that there is something else in the same row.
        if (!row)
            app.say([emptyText]);
        else if (row.activeFocus)
            app.say([row.title, row.body]);
        else
            row.forceActiveFocus();
    }

    // Not in the row, which is gone once they are closed. It leaves first.
    function dismiss(keys, index, byKeyboard) {
        awaited = byKeyboard ? { "index": index, "keys": keys } : null;
        // The tile may be gone by then.
        const center = notifications;
        motion.leave(index, () => center.closeAll(keys));
    }

    function dismissAll(keys) {
        const center = notifications;
        for (let i = 1; i < list.count; ++i)
            motion.leave(i, null);
        motion.leave(0, () => center.closeAll(keys));
    }

    // What the keyboard has dismissed, until it is gone. Plasma takes a moment for that.
    property var awaited: null

    onEntriesChanged: {
        if (!awaited || awaited.keys.some((key) => notifications.entryOf(key) !== null))
            return ;

        Qt.callLater(focusRow, awaited.index);
        awaited = null;
    }

    function enter(id, byKeyboard) {
        openGroup = id;
        first = 0;
        if (byKeyboard)
            Qt.callLater(focusRow, 0);

    }

    glyph: notifications.count > 0 ? "bell" : "bell-off"
    title: inside ? inside.name : i18n("Notifications")
    titleShort: inside ? "" : i18nc("short for Notifications", "Messages")
    status: inside ? i18np("%1 notification", "%1 notifications", inside.keys.length) : notifications.statusText
    statusShort: inside ? "" : notifications.statusShort
    active: notifications.count > 0
    accent: Theme.sand
    count: entries.length
    onSmallClicked: openList()
    repeater: list
    ids: entries.map((entry) => openGroup + " " + (entry.id || entry.keys[0]))
    badge: notifications.count
    emptyText: i18n("No notifications")
    // With room to spare, there is more of the text.
    readonly property int lowRow: Theme.messageRowHeight
    readonly property int highRow: lowRow + Theme.line(15)
    readonly property bool spacious: opened || count * (highRow + rowGap) <= height - headerHeight - 2 * Theme.tilePadding + Theme.px(4)

    rowHeight: spacious ? highRow : lowRow
    actions: [
        {
            "glyph": "trash",
            "text": inside ? i18nc("%1 is an application", "Clear notifications of %1", inside.name) : i18n("Clear notifications"),
            "enabled": notifications.count > 0,
            "run": () => dismissAll(inside ? inside.keys : notifications.kept.map((one) => one.key))
        },
        inside ? {
            "glyph": "back",
            "text": i18n("All notifications"),
            "run": () => enter("", false)
        } : {
            "glyph": "settings",
            "text": i18n("Notification settings"),
            "run": () => app.session.openSettings("notifications")
        }
    ]
    // Its last one is gone. A new one shall not open it again.
    onInsideChanged: Qt.callLater(forgetGroup)

    Repeater {
        id: list

        readonly property var page: tile.pageOf(tile.entries)

        model: tile.motion.places

        NotificationRow {
            required property int index

            entry: list.page[index] ?? nothing
            width: parent.width
            height: tile.rowHeight
            lines: tile.spacious ? 2 : 1
            app: tile.app
            enabled: !tile.app.layout.editing
            onUnfolded: (byKeyboard) => tile.enter(entry.id, byKeyboard)
            onDismissed: (byKeyboard) => tile.dismiss(entry.keys, index, byKeyboard)
        }
    }
}
