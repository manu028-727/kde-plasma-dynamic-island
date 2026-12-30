import QtQuick
import ".."
import "../theme"

// How far a song is, and the way to jump in it, for players that can do that.
Item {
    id: seekBar

    required property var media
    // While it is dragged, where it would go, from 0 to 1.
    property real wanted: -1
    readonly property bool dragging: wanted >= 0
    // In microseconds, also while it is dragged.
    readonly property real shownPosition: dragging ? wanted * media.length : media.position

    // For a screen reader, in seconds. Only when it gets here and after a step, or it would be
    // read out all the time.
    property real value: 0
    property string spokenTime: ""
    readonly property real minimumValue: 0
    readonly property real maximumValue: Math.round(media.length / 1000000)
    readonly property real stepSize: 5

    function skip(seconds) {
        media.seek(media.position + seconds * 1000000);
        value = Math.round(media.position / 1000000);
    }

    implicitHeight: Theme.px(4)
    activeFocusOnTab: media.canSeek
    Accessible.role: media.canSeek ? Accessible.Slider : Accessible.ProgressBar
    Accessible.name: i18n("Position in the song")
    Accessible.description: spokenTime
    Accessible.onIncreaseAction: skip(stepSize)
    Accessible.onDecreaseAction: skip(-stepSize)
    Keys.onLeftPressed: skip(-stepSize)
    Keys.onRightPressed: skip(stepSize)

    ProgressBar {
        id: bar

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: area.containsMouse || seekBar.dragging || seekBar.activeFocus ? Theme.px(6) : Theme.px(4)
        value: seekBar.dragging ? seekBar.wanted : seekBar.media.progress
        color: seekBar.media.accent
        dragged: seekBar.dragging

        Behavior on height {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(1, bar.value)) * (parent.width - width)
        width: Theme.px(12)
        height: width
        radius: width / 2
        color: Theme.text
        border.color: Theme.accent
        border.width: seekBar.activeFocus && !area.byMouse ? 2 : 0
        visible: scale > 0
        scale: area.containsMouse || seekBar.dragging || seekBar.activeFocus && !area.byMouse ? 1 : 0

        Behavior on scale {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    MouseArea {
        id: area

        property bool byMouse: false

        function at(mouse) {
            return Math.max(0, Math.min(1, (mouse.x - Theme.px(4)) / Math.max(1, seekBar.width)));
        }

        // Easier to hit than the bar itself.
        anchors.fill: parent
        anchors.leftMargin: -Theme.px(4)
        anchors.rightMargin: -Theme.px(4)
        anchors.topMargin: -Theme.px(8)
        anchors.bottomMargin: -Theme.px(8)
        enabled: seekBar.media.canSeek
        hoverEnabled: true
        preventStealing: true
        onPressed: (mouse) => {
            byMouse = true;
            seekBar.wanted = at(mouse);
        }
        onPositionChanged: (mouse) => {
            if (pressed)
                seekBar.wanted = at(mouse);

        }
        onReleased: {
            seekBar.media.seek(seekBar.wanted * seekBar.media.length);
            seekBar.wanted = -1;
        }
        onCanceled: seekBar.wanted = -1
    }

    onActiveFocusChanged: {
        if (activeFocus) {
            value = Math.round(media.position / 1000000);
            spokenTime = media.formatTime(media.position);
        } else {
            area.byMouse = false;
        }
    }
}
