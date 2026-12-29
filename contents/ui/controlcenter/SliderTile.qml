import QtQuick
import ".."
import "../theme"

// Volume or brightness. A small tile is the slider itself, upright or lying; a larger one
// also has its name, value and buttons.
Item {
    id: tile

    required property var app
    property string title: ""
    property string glyph: ""
    property string valueText: ""
    property real value: 0
    property real maximum: 100
    // By these names, a screen reader finds them. It works out a percentage from them, and the
    // value is one already, also with a volume that goes up to 150.
    readonly property real minimumValue: 0
    readonly property real maximumValue: 100
    readonly property real stepSize: keyboardStep
    // Muted: the slider still works, but looks switched off.
    property bool dimmed: false
    // Without an output or a backlight there is nothing to slide, but the buttons still work.
    property bool sliderEnabled: true
    property var actions: []

    readonly property bool usable: sliderEnabled && !app.layout.editing
    readonly property bool upright: height > width * 1.25
    readonly property bool large: width >= Theme.px(140) && height >= Theme.px(88)
    readonly property real ratio: maximum > 0 ? Math.max(0, Math.min(1, value / maximum)) : 0
    readonly property real keyboardStep: Math.max(1, Math.round(maximum / 20))

    signal moved(real value)

    function adjustBy(delta) {
        if (usable)
            moved(Math.max(0, Math.min(maximum, value + delta)));

    }

    activeFocusOnTab: usable
    Accessible.role: Accessible.Slider
    Accessible.name: title
    // The number is read anyway.
    Accessible.description: /^\d/.test(valueText) ? "" : valueText
    Accessible.onIncreaseAction: adjustBy(keyboardStep)
    Accessible.onDecreaseAction: adjustBy(-keyboardStep)
    Keys.onLeftPressed: adjustBy(-keyboardStep)
    Keys.onRightPressed: adjustBy(keyboardStep)
    Keys.onUpPressed: adjustBy(keyboardStep)
    Keys.onDownPressed: adjustBy(-keyboardStep)

    PlasmaLabel {
        visible: tile.large
        x: Theme.tilePadding
        anchors.verticalCenter: corner.verticalCenter
        width: corner.x - x - Theme.px(8)
        Accessible.ignored: true
        text: tile.title + "  " + tile.valueText
        color: Theme.text
        font.pixelSize: Theme.fontBody
        font.weight: Font.DemiBold
        elide: Text.ElideRight
    }

    TileActions {
        id: corner

        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.px(8)
        visible: tile.large
        actions: tile.actions
    }

    Rectangle {
        id: track

        // The filled part always has room for the symbol, so it reads as a knob at 0.
        readonly property real knob: Math.min(width, height)
        // It starts with its value, see Ring.qml.
        property bool settled: false

        function settle() {
            settled = true;
        }

        Component.onCompleted: Qt.callLater(settle)

        anchors.fill: parent
        anchors.margins: Theme.px(4)
        anchors.topMargin: tile.large ? Theme.px(44) : Theme.px(4)
        radius: Math.min(Theme.radiusTile - Theme.px(4), Math.min(width, height) / 2)
        color: tile.large ? Theme.raised : "transparent"
        border.color: Theme.sea
        border.width: tile.activeFocus && !area.byMouse ? 2 : 0

        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: tile.upright ? parent.width : track.knob + (parent.width - track.knob) * tile.ratio
            height: tile.upright ? track.knob + (parent.height - track.knob) * tile.ratio : parent.height
            radius: parent.radius
            color: !tile.sliderEnabled ? Theme.raised : tile.dimmed ? Theme.raisedPressed : Theme.text

            Behavior on width {
                enabled: !area.pressed && track.settled

                NumberAnimation {
                    duration: Theme.quickDuration
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on height {
                enabled: !area.pressed && track.settled

                NumberAnimation {
                    duration: Theme.quickDuration
                    easing.type: Easing.OutCubic
                }
            }
        }

        Glyph {
            x: (track.knob - width) / 2
            anchors.bottom: parent.bottom
            anchors.bottomMargin: (track.knob - height) / 2
            name: tile.glyph
            size: Math.min(Theme.px(20), track.knob * 0.56)
            color: !tile.sliderEnabled ? Theme.textFaint : tile.dimmed ? Theme.text : Theme.ink
        }

        PlasmaLabel {
            visible: !tile.large && !tile.upright && tile.width >= Theme.px(116)
            anchors.right: parent.right
            anchors.rightMargin: Theme.px(12)
            anchors.verticalCenter: parent.verticalCenter
            Accessible.ignored: true
            text: tile.valueText
            color: tile.ratio > 0.85 && !tile.dimmed ? Theme.ink : Theme.textMuted
            font.pixelSize: Theme.fontBody
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: area

            property bool byMouse: false

            function valueAt(mouse) {
                const length = (tile.upright ? height : width) - track.knob;
                const at = (tile.upright ? height - mouse.y : mouse.x) - track.knob / 2;
                return Math.round(Math.max(0, Math.min(1, at / Math.max(1, length))) * tile.maximum);
            }

            anchors.fill: parent
            hoverEnabled: true
            enabled: tile.usable
            preventStealing: true
            onPressed: (mouse) => {
                byMouse = true;
                tile.forceActiveFocus();
                tile.moved(valueAt(mouse));
            }
            onPositionChanged: (mouse) => {
                if (pressed)
                    tile.moved(valueAt(mouse));

            }
            onWheel: (wheel) => tile.adjustBy(wheel.angleDelta.y > 0 ? tile.keyboardStep : -tile.keyboardStep)
        }
    }

    onActiveFocusChanged: {
        if (!activeFocus)
            area.byMouse = false;

    }
}
