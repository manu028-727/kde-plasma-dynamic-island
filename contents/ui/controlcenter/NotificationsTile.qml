import QtQuick
import ".."
import "../system/NotificationRules.js" as Rules
import "../theme"

// The notifications that nobody has dismissed yet, by application. One with several opens to
// show each of them.
ListTile {
    id: tile

    required property var app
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

    // Not in the row, which is gone once they are closed.
    function dismiss(keys, index, byKeyboard) {
        awaited = byKeyboard ? { "index": index, "keys": keys } : null;
        notifications.closeAll(keys);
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
    status: inside ? i18np("%1 notification", "%1 notifications", inside.keys.length) : notifications.statusText
    active: notifications.count > 0
    accent: Theme.sand
    count: entries.length
    badge: notifications.count
    emptyText: i18n("No notifications")
    rowHeight: Math.max(Theme.px(48), Theme.line(31) + Theme.px(8))
    actions: [
        {
            "glyph": "trash",
            "text": inside ? i18nc("%1 is an application", "Clear notifications of %1", inside.name) : i18n("Clear notifications"),
            "enabled": notifications.count > 0,
            "run": () => notifications.closeAll(inside ? inside.keys : notifications.kept.map((one) => one.key))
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
    Accessible.role: Accessible.Grouping
    Accessible.name: title
    Accessible.description: status

    Repeater {
        id: list

        readonly property var page: tile.pageOf(tile.entries)

        model: page.length

        NotificationRow {
            required property int index

            entry: list.page[index] ?? nothing
            width: parent.width
            height: tile.rowHeight
            app: tile.app
            enabled: !tile.app.layout.editing
            onUnfolded: (byKeyboard) => tile.enter(entry.id, byKeyboard)
            onDismissed: (byKeyboard) => tile.dismiss(entry.keys, index, byKeyboard)
        }
    }
}
