import QtQuick

// What one notification says, for as long as it is on screen. It stays as it was when the
// notification is gone, so that it can fade out with it.
Item {
    id: content

    required property var center
    property string key: ""
    property bool withPictures: true
    readonly property int row: center.rowOf(key)
    readonly property bool there: row >= 0

    property string appName: ""
    property string title: ""
    property string body: ""
    property color accent: "transparent"
    property var appIcon: null
    property var icon: null
    // Null if there is none. In a property of its own, because a picture gets lost inside of a
    // JavaScript object.
    property var picture: null
    property bool critical: false
    property bool closable: true
    // { label, hint } if it takes an answer.
    property var answer: null
    // { name, label } each.
    property var buttons: []
    // Its application has a window that can come to the front instead.
    property bool hasWindow: false

    // Not in a binding: looking for the window takes a moment.
    function lookForWindow() {
        hasWindow = there && !center.canOpen(row) && center.hasWindow(row);
    }

    onKeyChanged: {
        if (key !== "")
            lookForWindow();

    }

    component Kept: Binding {
        when: content.there
        restoreMode: Binding.RestoreNone
    }

    Kept on appName {
        value: content.center.appName(content.row)
    }

    Kept on title {
        value: content.center.title(content.row)
    }

    Kept on body {
        value: content.center.body(content.row)
    }

    Kept on accent {
        value: content.center.accent(content.row)
    }

    Kept on appIcon {
        value: content.center.appIcon(content.row)
    }

    Kept on icon {
        value: content.center.icon(content.row)
    }

    Kept on picture {
        value: content.withPictures ? content.center.image(content.row) : null
    }

    Kept on critical {
        value: content.center.isCritical(content.row)
    }

    Kept on closable {
        value: content.center.isClosable(content.row)
    }

    Kept on answer {
        value: content.center.replyOf(content.row)
    }

    Kept on buttons {
        value: (content.hasWindow ? [{
                "name": "",
                "label": i18n("Open")
            }] : []).concat(content.center.actions(content.row))
    }
}
