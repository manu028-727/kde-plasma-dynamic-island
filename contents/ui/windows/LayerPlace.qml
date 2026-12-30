import QtQuick
import org.kde.layershell as LayerShell
import "../placement/IslandPlacement.js" as Placement

// Keeps a window exactly where it should be, with the protocol that Plasma's own panels use.
//
// An ordinary window that overlaps a panel is pushed out from under it by KWin 6.8 and newer,
// each time it gets or loses the focus or changes its size. The island can only move back one
// frame later, so everybody sees it jump. A window of this kind is never moved by anybody else.
//
// It has a file of its own because the module may be missing. FloatingWindow then goes without.
QtObject {
    id: place

    required property var window
    property var layer: null
    // The screen it has opened on. Its place is measured from there, even if it has been dragged
    // to another one in the meantime.
    property string screenName: ""
    property point origin: Qt.point(0, 0)

    readonly property Component probe: Window {
    }

    // Not with Plasma 6.5 and older, whose KWin leaves ordinary windows where they are. Looking at
    // what a window has to offer already turns it into one of these, so this looks at another one.
    function isUsable() {
        const other = probe.createObject();
        const usable = other.LayerShell.Window?.screen !== undefined;
        other.destroy();
        return usable;
    }

    // Has to happen before the window opens.
    function prepare() {
        layer = window.LayerShell.Window;
        // To KWin it is a panel, like the ordinary windows of the island. See FloatingWindow.
        layer.scope = "dock";
        layer.layer = LayerShell.Window.LayerTop;
        layer.anchors = LayerShell.Window.AnchorTop | LayerShell.Window.AnchorLeft;
        // Measured from the edges of the screen, whatever panels there are.
        layer.exclusionZone = -1;
    }

    // Right after it has opened, before anything of it can be seen. While it opens, Qt gives it
    // the screen that its place is on. Later the same thing would say where it has been dragged.
    function opened() {
        const screen = window.contentItem.Screen;
        screenName = screen.name;
        origin = Qt.point(screen.virtualX, screen.virtualY);
        move();
    }

    function move() {
        // The screens may have been arranged differently.
        const screen = Placement.screensFrom(Application.screens).find((entry) => entry.name === screenName);
        if (screen)
            origin = Qt.point(screen.x, screen.y);

        layer.margins = {
            "left": window.targetX - origin.x,
            "top": window.targetY - origin.y,
            "right": 0,
            "bottom": 0
        };
    }

    function takeKeyboard(takes) {
        if (!layer)
            return ;

        layer.keyboardInteractivity = takes ? LayerShell.Window.KeyboardInteractivityOnDemand : LayerShell.Window.KeyboardInteractivityNone;
    }
}
