pragma Singleton

import QtQuick
import org.kde.kirigami as Kirigami

// How the island looks: every colour, font size, corner, distance and duration.
QtObject {
    // ---- Surfaces, from the island itself up ----

    readonly property color island: "#050507"
    readonly property color islandEdge: "#202027"
    // Tiles stand on cards, list rows and pictures on tiles.
    readonly property color card: "#101116"
    readonly property color cardEdge: "#202129"
    readonly property color tile: "#15161d"
    readonly property color tileActive: "#171821"
    readonly property color tileHover: "#1a1b24"
    readonly property color tilePressed: "#242630"
    readonly property color edge: "#2a2b35"
    readonly property color edgeStrong: "#6a6b78"
    // The empty part of a progress bar.
    readonly property color track: "#24242b"
    readonly property color button: "#17171d"
    readonly property color buttonHover: "#2d2d35"
    readonly property color buttonPressed: "#484852"

    // ---- Text and symbols ----

    readonly property color text: "#f8f8fb"
    readonly property color textSoft: "#c9c9d2"
    readonly property color textMuted: "#94959f"
    readonly property color textFaint: "#777884"
    // Symbols that only fill a place, such as the dot in the idle pill.
    readonly property color placeholder: "#303039"

    // ---- Accents ----

    readonly property color focus: "#8e8eff"
    readonly property color blue: "#5ac8fa"
    readonly property color strongBlue: "#0a84ff"
    readonly property color green: "#34c759"
    readonly property color yellow: "#ffd60a"
    readonly property color orange: "#ff9f0a"
    readonly property color red: "#ff453a"
    readonly property color purple: "#bf5af2"
    readonly property color pink: "#c026d3"

    // ---- Font sizes, in pixels ----

    readonly property int fontTiny: 8
    readonly property int fontSmall: 9
    readonly property int fontBody: 10
    readonly property int fontLabel: 11
    readonly property int fontTitle: 12
    readonly property int fontHeading: 13
    readonly property int fontLarge: 15

    // ---- Corners. The pill and anything else fully round uses half its height. ----

    readonly property int radiusControlCenter: 34
    readonly property int radiusActivity: 26
    readonly property int radiusCard: 18
    readonly property int radiusPicture: 16
    readonly property int radiusRow: 12
    readonly property int radiusLabel: 9

    // ---- Distances ----

    readonly property int paddingControlCenter: 14
    readonly property int paddingActivity: 12
    readonly property int paddingTile: 10
    // Between the tiles of the control center.
    readonly property int gap: 8

    // ---- Durations, in milliseconds. They follow the animation speed set in Plasma. ----

    // 1 at Plasma's normal speed, 0 when animations are switched off.
    readonly property real speed: Kirigami.Units.longDuration / 200
    readonly property bool animated: speed > 0
    // The island opening and closing.
    readonly property int morphDuration: Math.round(340 * speed)
    readonly property int progressDuration: Math.round(260 * speed)
    // Small things: hovering, tiles making room.
    readonly property int quickDuration: Math.round(105 * speed)
}
