pragma Singleton

import QtQuick
import org.kde.kirigami as Kirigami

// How the island looks: every colour, font size, corner, distance and duration.
//
// The colours are those of the project's logo: an island at night, with the sea around it.
QtObject {
    // ---- Surfaces ----

    readonly property color island: "#07090b"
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
    readonly property color textSoft: "#cbd5e1"
    readonly property color textMuted: "#94a3b8"
    readonly property color textFaint: "#64748b"
    // On an accent colour or on white.
    readonly property color ink: "#061018"

    // ---- Accents, and what they stand for ----

    // On, connected, in progress, focused.
    readonly property color sea: "#26b8ff"
    // Good: charged, reachable, done.
    readonly property color mint: "#63e6be"
    // Wants attention.
    readonly property color sand: "#f8d66d"
    // Trouble.
    readonly property color coral: "#ff6b5e"

    // ---- Font sizes, in pixels ----

    readonly property int fontSmall: 11
    readonly property int fontBody: 12
    readonly property int fontPill: 13
    readonly property int fontTitle: 14
    readonly property int fontLarge: 16

    // ---- Corners. The pill and anything else fully round uses half its height. ----

    readonly property int radiusControlCenter: 36
    readonly property int radiusActivity: 30
    readonly property int radiusTile: 20
    readonly property int radiusPicture: 14
    readonly property int radiusRow: 12

    // ---- Distances ----

    readonly property int pillHeight: 36
    // From the pill's edge to the round picture, and to a text.
    readonly property int pillInset: 6
    readonly property int pillPadding: 15
    readonly property int pillGap: 9
    readonly property int pillTextMaximum: 168
    readonly property int padding: 16
    readonly property int tilePadding: 12
    // Between the tiles of the control center.
    readonly property int gap: 8

    // ---- Motion. All of it follows the animation speed set in Plasma. ----

    // 1 at Plasma's normal speed, 0 when animations are switched off.
    readonly property real speed: Kirigami.Units.longDuration / 200
    readonly property bool animated: speed > 0
    // How long the shape takes to swing once, in seconds: opening, and closing.
    readonly property real openingSwing: 0.38
    readonly property real closingSwing: 0.3
    // In milliseconds. Content leaves faster than it arrives.
    readonly property int fadeOutDuration: Math.round(90 * speed)
    readonly property int fadeInDuration: Math.round(200 * speed)
    readonly property int quickDuration: Math.round(120 * speed)
    readonly property int progressDuration: Math.round(260 * speed)
}
