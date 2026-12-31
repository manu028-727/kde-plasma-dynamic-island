pragma Singleton

import QtQuick
import org.kde.kirigami as Kirigami
import "../system/AccentColor.js" as AccentColor

// How the island looks: every colour, font size, corner, distance and duration.
//
// The colours are those of the project's logo: an island at night, with the sea around it. Only
// the accent can be another one.
QtObject {
    id: theme

    // ---- From the settings, set by main.qml ----

    // 1 is the normal size of everything, and of the text on top of that.
    property real size: 1
    property real textSize: 1
    // Of the island itself, from 0 to 1. What stands on it stays solid.
    property real transparency: 0
    // Whatever colour that is. What is used of it can be read on black.
    property color wantedAccent: sea
    // It starts with its colour. Later on, it fades into another one.
    property bool settled: false

    // Every length goes through one of these: px() for shapes and distances, line() for the
    // height of a line of text and whatever has to grow with it.
    function px(length) {
        return size === 1 ? length : Math.round(length * size);
    }

    function line(height) {
        return size * textSize === 1 ? height : Math.ceil(height * size * textSize);
    }

    function font(pixels) {
        return Math.max(8, Math.round(pixels * size * textSize));
    }

    // ---- Surfaces ----

    readonly property color island: Qt.alpha("#07090b", 1 - transparency)
    readonly property color islandEdge: "#1c2126"
    readonly property color tile: "#12161a"
    readonly property color tileHover: "#181d22"
    readonly property color tilePressed: "#20262c"
    // On a tile: round buttons, list rows, the empty part of a ring or bar.
    readonly property color raised: "#232a31"
    readonly property color raisedHover: "#2e363e"
    readonly property color raisedPressed: "#3a444d"

    // ---- Text and symbols ----

    readonly property color text: "#f8fafc"
    readonly property color textSoft: clearer("#cbd5e1")
    readonly property color textMuted: clearer("#94a3b8")
    readonly property color textFaint: "#64748b"
    // Quieter text gets lighter when what is behind the island shines through.
    function clearer(quiet) {
        return Qt.tint(quiet, Qt.alpha("#f8fafc", Math.min(1, transparency * 1.7)));
    }

    // On an accent colour or on white.
    readonly property color ink: "#061018"

    // ---- Accents, and what they stand for ----

    // On, connected, chosen, focused.
    property color accent: steadyAccent
    // The same without the fading, for whatever fades by itself.
    readonly property color steadyAccent: {
        const readable = AccentColor.readable(wantedAccent.r, wantedAccent.g, wantedAccent.b);
        return Qt.rgba(readable.r, readable.g, readable.b, 1);
    }

    Behavior on accent {
        enabled: theme.settled

        ColorAnimation {
            duration: theme.fadeInDuration
        }
    }

    // How far along something is, or how full. Yellow and red mean something there, so it isn't
    // in the accent colour if that is one of these.
    readonly property color progress: AccentColor.isSignal(steadyAccent.r, steadyAccent.g, steadyAccent.b) ? textSoft : accent
    // The island's own accent.
    readonly property color sea: "#26b8ff"
    // Good: charged, reachable, done.
    readonly property color mint: "#63e6be"
    // Wants attention.
    readonly property color sand: "#f8d66d"
    // Trouble.
    readonly property color coral: "#ff6b5e"

    // ---- Font sizes, in pixels ----

    readonly property int fontSmall: font(11)
    readonly property int fontBody: font(12)
    readonly property int fontPill: font(13)
    readonly property int fontTitle: font(14)
    readonly property int fontLarge: font(16)

    // ---- Corners. The pill and anything else fully round uses half its height. ----

    readonly property int radiusControlCenter: px(36)
    readonly property int radiusActivity: px(30)
    readonly property int radiusTile: px(20)
    readonly property int radiusPicture: px(14)
    readonly property int radiusRow: px(12)

    // ---- Distances ----

    readonly property int pillHeight: px(36)
    // Between the pill and the bubble, and from the bubble's edge to what is in it.
    readonly property int bubbleGap: px(7)
    readonly property int bubbleInset: px(5)
    // From the pill's edge to the round picture, and to a text.
    readonly property int pillInset: px(6)
    readonly property int pillPadding: px(15)
    readonly property int pillGap: px(9)
    readonly property int pillTextMaximum: line(168)
    readonly property int padding: px(16)
    readonly property int tilePadding: px(12)
    // Between the tiles of the control center.
    readonly property int gap: px(8)
    // Of the rows in a list: one with a name, a device, and a message.
    readonly property int rowHeight: px(35)
    readonly property int deviceRowHeight: Math.max(px(42), line(31) + px(8))
    readonly property int messageRowHeight: Math.max(px(44), line(31) + px(8))
    // Of a button with a word on it.
    readonly property int buttonHeight: Math.max(px(30), line(17) + px(10))

    // ---- Motion. All of it follows the animation speed set in Plasma. ----

    // 1 at Plasma's normal speed, less if it is faster, 0 when animations are switched off.
    readonly property real plasmaSpeed: Kirigami.Units.longDuration / 200
    // The island covers long distances. At twice the speed, it would only have a handful of
    // frames for them and seem to jump, so it only follows a part of the way.
    // Switched off it is 0, or a single millisecond.
    readonly property real speed: plasmaSpeed < 0.05 || plasmaSpeed >= 1 ? plasmaSpeed : 0.6 + 0.4 * plasmaSpeed
    readonly property bool animated: speed > 0
    // How long the shape takes to swing once, in seconds: opening, and closing. A short way
    // takes a little less, a long one a little more.
    readonly property real openingSwing: 0.46
    readonly property real closingSwing: 0.4

    function swingFor(distance, isOpening) {
        return (isOpening ? openingSwing : closingSwing) * (0.8 + 0.3 * Math.min(1, distance / px(500)));
    }

    // In milliseconds. Content leaves faster than it arrives.
    readonly property int fadeOutDuration: Math.round(110 * speed)
    readonly property int fadeInDuration: Math.round(240 * speed)
    readonly property int quickDuration: Math.round(140 * speed)
    // Something that slides to another place.
    readonly property int slideDuration: Math.round(280 * speed)
    // The bubble coming out of the pill, slowly enough to see how it lets go, and going back in.
    readonly property int splitDuration: Math.round(620 * speed)
    readonly property int mergeDuration: Math.round(420 * speed)
    // The pill and the bubble changing places.
    readonly property int tradeDuration: Math.round(760 * speed)
    readonly property int progressDuration: Math.round(260 * speed)
}
