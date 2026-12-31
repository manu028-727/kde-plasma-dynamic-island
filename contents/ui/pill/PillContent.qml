import QtQuick
import ".."
import "../theme"

// One activity in the pill: a round picture, a text, and something small at the end. How wide
// that makes the pill is worked out in ActivityProvider.qml.
Item {
    id: content

    required property var app
    property string key: "idle"
    property bool live: true
    // Not one that is fading out: it keeps its text.
    property bool current: true
    property real pictureOpacity: 1
    readonly property var provider: app.activities.providerByKey(key)

    Loader {
        id: visual

        x: Theme.pillInset
        y: Theme.pillInset
        width: Theme.pillHeight - 2 * Theme.pillInset
        height: width
        opacity: content.pictureOpacity
        active: content.live
        sourceComponent: content.provider?.visualComponent ?? null
    }

    PlasmaLabel {
        anchors.left: parent.left
        anchors.leftMargin: visual.item ? Theme.pillHeight - Theme.pillInset + Theme.pillGap : Theme.pillPadding
        anchors.right: trailing.item ? trailing.left : parent.right
        anchors.rightMargin: trailing.item ? Theme.pillGap : Theme.pillPadding
        height: parent.height
        color: Theme.text
        font.pixelSize: Theme.fontPill
        font.weight: Font.DemiBold
        font.features: ({
            "tnum": 1
        })
        elide: Text.ElideRight
        horizontalAlignment: visual.item || trailing.item ? Text.AlignLeft : Text.AlignHCenter
        maximumLineCount: 1
        verticalAlignment: Text.AlignVCenter

        Binding on text {
            // Not before there is room for it: the pill grows a moment later.
            when: content.current && (content.provider?.pillWidth ?? 0) <= content.app.island.pillWidth
            value: content.provider?.shownText ?? ""
            restoreMode: Binding.RestoreNone
        }
    }

    Loader {
        id: trailing

        anchors.right: parent.right
        anchors.rightMargin: Theme.pillPadding
        width: content.provider?.trailingWidth ?? 0
        height: parent.height
        active: content.live
        sourceComponent: content.provider?.trailingComponent ?? null
    }
}
