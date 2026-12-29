import QtQuick
import QtQuick.Shapes
import "../theme"
import "Split.js" as Split

// The pill with the bubble on its way out of it, or back in.
Item {
    id: split

    // How far the bubble is out, in pixels.
    property real way: 0
    property bool toTheLeft: false

    Shape {
        // Half a pixel, for the line's own width.
        x: 0.5
        y: 0.5
        width: split.width - 1
        height: split.height - 1
        preferredRendererType: Shape.CurveRenderer
        transform: Scale {
            origin.x: (split.width - 1) / 2
            xScale: split.toTheLeft ? -1 : 1
        }

        ShapePath {
            fillColor: Theme.island
            strokeColor: Theme.islandEdge
            strokeWidth: 1

            PathSvg {
                path: Split.outline(Math.max(1, split.width - 1), Math.max(1, split.height - 1), split.way)
            }
        }
    }
}
