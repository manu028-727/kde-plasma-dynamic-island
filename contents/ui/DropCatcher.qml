import QtQuick
import "system/DropContent.js" as DropContent

// Where files, links and texts can be dropped: on the island itself, or on one of the devices.
// See system/Outbox.qml for what happens with them.
DropArea {
    id: catcher

    required property var outbox
    // The device it stands for, "" for the island.
    property string deviceId: ""

    // Never "move": the program it comes from may delete its file after that.
    function actionFor(event) {
        return event.supportedActions & Qt.CopyAction ? Qt.CopyAction : event.supportedActions & Qt.LinkAction ? Qt.LinkAction : Qt.IgnoreAction;
    }

    onEntered: (drag) => {
        const action = actionFor(drag);
        // Only what it is, not what is in it: that can often be read only once.
        if (action === Qt.IgnoreAction || !drag.hasUrls && !drag.hasText || !outbox.enter(catcher))
            drag.accepted = false;
        else
            drag.accept(action);
    }
    onExited: outbox.leave(catcher)
    onDropped: (drop) => {
        let urls = Array.from(drop.urls);
        // Without the desktop's file transfer portal, Qt finds none.
        if (urls.length === 0 && drop.hasUrls)
            urls = DropContent.addresses(drop.getDataAsString("text/uri-list"));

        const text = drop.hasText ? drop.text : "";
        drop.accept(actionFor(drop));
        outbox.drop(catcher, urls, text);
    }
    Component.onDestruction: outbox.lose(catcher)
}
