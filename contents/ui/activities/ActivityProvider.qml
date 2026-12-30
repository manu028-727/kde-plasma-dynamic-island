import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// Something the island can show. While active, the one with the highest priority is in the
// pill. To add one, make a file like MediaActivity.qml and list it in main.qml.
QtObject {
    id: provider

    property string key: ""
    property bool active: false
    property int priority: 0
    // It goes on for a while, so it can share the island with something else. Then one of them is
    // in the bubble. That is the one with the higher ringFit: how well a ring alone can show it.
    property bool lasts: false
    property int ringFit: 0
    // For the tooltip and screen readers.
    property string title: ""
    property string subtitle: ""
    property color accent: Theme.accent

    // ---- In the pill, from left to right: a round picture, a text, and something small ----

    property Component visualComponent: null
    property string compactText: title
    // What is measured for the width of the pill.
    property string measuredText: shownText
    // What is on screen. It stays as it was when the activity is over, so it can fade out.
    property string shownText: ""

    function keepText() {
        if (active)
            shownText = compactText;

    }

    // Later, because the end of an activity and the loss of its text come in any order.
    onCompactTextChanged: Qt.callLater(keepText)
    onActiveChanged: {
        Qt.callLater(keepText);
        Qt.callLater(keepSize);
    }
    Component.onCompleted: {
        keepText();
        keepSize();
    }

    property Component trailingComponent: null
    property int trailingWidth: 0
    property int minimumWidth: 0
    // The pill is as wide as this needs. The text is what gets shortened.
    readonly property int pillWidth: {
        const leading = visualComponent ? Theme.pillHeight - Theme.pillInset + Theme.pillGap : Theme.pillPadding;
        const text = Math.min(Theme.pillTextMaximum, Math.ceil(metrics.advanceWidth) + 1);
        const trailing = trailingComponent ? Theme.pillGap + trailingWidth : 0;
        // Even, so that it can be exactly in the middle of the screen.
        return 2 * Math.ceil(Math.max(minimumWidth, leading + text + trailing + Theme.pillPadding) / 2);
    }

    // ---- In the bubble. Round, and as high as the pill. ----

    property Component bubbleComponent: visualComponent

    // A middle click on it.
    function pause() {
    }

    // ---- Open ----

    property Component expandedComponent: null
    property size expandedSize: Qt.size(Theme.px(360), Theme.px(104))
    // The size it had when it was over. It keeps that while it fades out.
    property size lastSize: Qt.size(0, 0)
    readonly property size openSize: active || lastSize.width <= 0 ? expandedSize : lastSize

    function keepSize() {
        if (active)
            lastSize = expandedSize;

    }

    // Later, because the end of an activity and of what is in it come in any order.
    onExpandedSizeChanged: Qt.callLater(keepSize)
    // How long it stays open when it opens by itself.
    property int autoCloseMs: 3000
    property bool keepsTime: false
    // Whether it can be pushed aside with a swipe.
    property bool dismissable: false

    function dismiss() {
    }

    property TextMetrics metrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontPill
        font.weight: Font.DemiBold
        text: provider.measuredText
    }
}
