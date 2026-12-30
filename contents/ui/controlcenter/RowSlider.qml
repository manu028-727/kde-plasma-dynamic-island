import QtQuick
import ".."
import "../theme"

// A thin slider for a row of a tile, from 0 to 100.
Item {
    id: slider

    property string name: ""
    property real value: 0
    property bool dimmed: false

    readonly property real minimumValue: 0
    readonly property real maximumValue: 100
    readonly property real stepSize: 5

    signal moved(real value)

    function adjustBy(delta) {
        moved(Math.max(0, Math.min(100, value + delta)));
    }

    activeFocusOnTab: enabled
    Accessible.role: Accessible.Slider
    Accessible.name: name
    Accessible.onIncreaseAction: adjustBy(stepSize)
    Accessible.onDecreaseAction: adjustBy(-stepSize)
    Keys.onLeftPressed: adjustBy(-stepSize)
    Keys.onRightPressed: adjustBy(stepSize)

    ProgressBar {
        id: bar

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: Theme.px(4)
        value: slider.value / 100
        color: slider.dimmed ? Theme.textFaint : Theme.text
        dragged: area.pressed
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(1, bar.value)) * (parent.width - width)
        width: Theme.px(12)
        height: width
        radius: width / 2
        color: slider.dimmed ? Theme.textMuted : Theme.text
        border.color: Theme.accent
        border.width: slider.activeFocus && !area.byMouse ? 2 : 0
    }

    MouseArea {
        id: area

        property bool byMouse: false

        function at(mouse) {
            return Math.round(Math.max(0, Math.min(1, (mouse.x - Theme.px(6)) / Math.max(1, width - Theme.px(12)))) * 100);
        }

        anchors.fill: parent
        preventStealing: true
        onPressed: (mouse) => {
            byMouse = true;
            slider.moved(at(mouse));
        }
        onPositionChanged: (mouse) => slider.moved(at(mouse))
    }

    onActiveFocusChanged: {
        if (!activeFocus)
            area.byMouse = false;

    }
}
