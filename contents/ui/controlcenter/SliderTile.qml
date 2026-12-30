import QtQuick
import ".."
import "../pill"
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
    // What a click on the symbol does, if it does something: { text, run }
    property var symbolAction: null
    // A line across it, for the volume that is as loud as it was recorded. 0 for none.
    property real mark: 0

    readonly property bool usable: sliderEnabled && !app.layout.editing
    readonly property bool upright: height > width * 1.25
    readonly property bool large: width >= Theme.px(140) && height >= Theme.px(88)
    // The heading has little room, so everything around it takes less.
    readonly property bool tight: width < Theme.px(190)
    readonly property real ratio: maximum > 0 ? Math.max(0, Math.min(1, value / maximum)) : 0
    readonly property real keyboardStep: 5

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

    Caption {
        id: heading

        visible: tile.large
        x: tile.tight ? Theme.px(10) : Theme.tilePadding
        anchors.verticalCenter: corner.verticalCenter
        width: Math.min(naturalWidth, corner.x - x - Theme.px(tile.tight ? 4 : 8))
        words: tile.title
        color: Theme.text
        font.pixelSize: Theme.fontBody
        font.weight: Font.DemiBold
    }

    Caption {
        // All of the number, or nothing.
        visible: tile.large && naturalWidth <= width
        anchors.left: heading.right
        anchors.leftMargin: Theme.px(8)
        anchors.right: corner.left
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: corner.verticalCenter
        words: tile.valueText
        color: Theme.textMuted
        font.pixelSize: Theme.fontBody
    }

    TileActions {
        id: corner

        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.px(8)
        anchors.rightMargin: Theme.px(tile.tight ? 6 : 8)
        visible: tile.large
        actions: tile.actions
    }

    // The value, at the end of the track.
    component ValueText: PlasmaLabel {
        // Where what it is in begins, from the top of the track.
        property real atY: 0

        visible: !tile.large && (tile.upright ? tile.sliderEnabled && tile.height >= Theme.px(130) && implicitWidth <= track.width : tile.width >= Theme.px(116))
        x: tile.upright ? (track.width - width) / 2 : track.width - width - Theme.px(12)
        y: (tile.upright ? Theme.px(9) : (track.height - height) / 2) - atY
        Accessible.ignored: true
        text: tile.upright ? i18nc("a percentage", "%1%", Math.round(tile.value)) : tile.valueText
        font.pixelSize: tile.upright ? Theme.fontSmall : Theme.fontBody
        font.weight: Font.DemiBold
    }

    Rectangle {
        id: track

        // The filled part always has room for the symbol, so it reads as a knob at 0.
        readonly property real knob: Math.min(width, height, Theme.px(52))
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
        border.color: Theme.accent
        border.width: tile.activeFocus && !area.byMouse ? 2 : 0

        ValueText {
            color: tile.mark > 0 && tile.value > tile.mark ? Theme.sand : Theme.textMuted
        }

        Rectangle {
            id: filled

            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: tile.upright ? parent.width : track.knob + (parent.width - track.knob) * tile.ratio
            height: tile.upright ? track.knob + (parent.height - track.knob) * tile.ratio : parent.height
            radius: parent.radius
            clip: true
            color: !tile.sliderEnabled ? Theme.raised : tile.dimmed ? Theme.raisedPressed : Theme.text

            // The same number again, readable on the filled part.
            ValueText {
                atY: track.height - filled.height
                color: tile.dimmed || !tile.sliderEnabled ? Theme.text : Theme.ink
            }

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

        // As loud as it was recorded. Beyond it, the sound may suffer.
        Rectangle {
            readonly property real at: track.knob + ((tile.upright ? parent.height : parent.width) - track.knob) * tile.mark / tile.maximum

            // Not where the number is.
            visible: tile.sliderEnabled && tile.mark > 0 && tile.mark < tile.maximum && (tile.large || tile.upright || tile.width >= Theme.px(196))
            x: tile.upright ? (parent.width - width) / 2 : at - width / 2
            y: tile.upright ? parent.height - at - height / 2 : (parent.height - height) / 2
            width: tile.upright ? Theme.px(10) : Theme.px(2)
            height: tile.upright ? Theme.px(2) : Theme.px(10)
            radius: Theme.px(1)
            color: tile.value > tile.mark && !tile.dimmed ? Qt.alpha(Theme.ink, 0.35) : Qt.alpha(Theme.text, 0.35)
        }

        Glyph {
            x: tile.upright ? (track.width - width) / 2 : (track.knob - width) / 2
            y: tile.upright ? track.height - (track.knob + height) / 2 : (track.height - height) / 2
            name: tile.glyph
            size: Math.min(Theme.px(20), track.knob * 0.56)
            color: !tile.sliderEnabled ? Theme.textFaint : tile.dimmed ? Theme.text : Theme.ink
        }

        MouseArea {
            id: area

            property bool byMouse: false

            function valueAt(mouse) {
                const length = (tile.upright ? height : width) - track.knob;
                const at = (tile.upright ? height - mouse.y : mouse.x) - track.knob / 2;
                return Math.round(Math.max(0, Math.min(1, at / Math.max(1, length))) * tile.maximum);
            }

            // On the symbol, which is a button as long as the pointer doesn't move.
            function hitsSymbol(mouse) {
                return tile.symbolAction !== null && (tile.upright ? height - mouse.y : mouse.x) < track.knob;
            }

            property bool clicking: false
            property point start: Qt.point(0, 0)

            anchors.fill: parent
            hoverEnabled: true
            enabled: tile.usable
            preventStealing: true
            onPressed: (mouse) => {
                byMouse = true;
                tile.forceActiveFocus();
                start = Qt.point(mouse.x, mouse.y);
                clicking = hitsSymbol(mouse);
                if (!clicking)
                    tile.moved(valueAt(mouse));

            }
            onPositionChanged: (mouse) => {
                if (!pressed)
                    return ;

                if (clicking && Math.abs(mouse.x - start.x) + Math.abs(mouse.y - start.y) > Theme.px(4))
                    clicking = false;

                if (!clicking)
                    tile.moved(valueAt(mouse));

            }
            onReleased: {
                if (clicking)
                    tile.symbolAction.run();

                clicking = false;
            }
            onCanceled: clicking = false
            // While the page scrolls, it goes on scrolling, whatever gets under the pointer.
            onWheel: (wheel) => {
                if (Date.now() - tile.app.scrolledAt < 400) {
                    tile.app.scrolledAt = Date.now();
                    wheel.accepted = false;
                } else {
                    steps.scroll(wheel);
                }
            }
        }

        VolumeWheel {
            id: steps

            onStep: (up, small) => tile.adjustBy((up ? 1 : -1) * (small ? 1 : tile.keyboardStep))
        }
    }

    onActiveFocusChanged: {
        if (!activeFocus)
            area.byMouse = false;

    }
}
