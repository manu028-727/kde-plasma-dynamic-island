import QtQuick
import QtQuick.Shapes
import "glyphs.js" as Glyphs
import "theme"

// One of the symbols in glyphs.js.
Item {
    id: glyph

    property string name: ""
    property color color: Theme.text
    property real size: 18
    // On the 24 by 24 grid.
    property real weight: 1.9

    implicitWidth: size
    implicitHeight: size

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: glyph.size / 24
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: glyph.color
            strokeWidth: glyph.weight
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: Glyphs.line(glyph.name)
            }
        }

        ShapePath {
            strokeColor: "transparent"
            fillColor: glyph.color

            PathSvg {
                path: Glyphs.fill(glyph.name)
            }
        }
    }
}
