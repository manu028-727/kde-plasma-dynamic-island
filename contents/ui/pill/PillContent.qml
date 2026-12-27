import QtQuick
import QtQuick.Layouts
import "../theme"

// What is inside the pill: a round picture and the rest of the current activity. The closed
// island and the open one while it grows both use this, so nothing jumps between them.
RowLayout {
    id: content

    required property var app
    property bool live: true

    anchors.fill: parent
    anchors.leftMargin: 6
    anchors.rightMargin: 6
    anchors.topMargin: 4
    anchors.bottomMargin: 4
    spacing: 5

    Loader {
        Layout.preferredWidth: content.app.pillHeight - 8
        Layout.preferredHeight: content.app.pillHeight - 8
        active: content.live
        sourceComponent: content.app.activities.visualComponentFor("auto")
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true

        Loader {
            anchors.fill: parent
            active: content.live
            sourceComponent: content.app.activities.compactComponentFor("auto")
        }
    }

    Rectangle {
        visible: !content.app.activities.busy
        Layout.preferredWidth: 5
        Layout.preferredHeight: 5
        radius: 3
        color: Theme.placeholder
    }
}
