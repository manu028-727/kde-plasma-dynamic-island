import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import "../pill"

// The window of the closed island. It is exactly as large as the pill, so nothing around it
// loses clicks, and it never takes the keyboard.
FloatingWindow {
    id: pillWindow

    required property var app
    required property var controller
    required property var mover
    // Off while the open island has taken its place.
    property bool shown: true
    // Hidden while the copy in DragWindow follows the pointer. This window stays where it is
    // until the drop, because positions measured from a window that moves would jitter.
    property bool replaced: false

    targetX: mover.rest.x
    targetY: mover.rest.y
    takesInput: shown

    mainItem: PlasmaCore.ToolTipArea {
        id: toolTip

        width: view.width
        height: view.height
        active: pillWindow.shown && !pillWindow.mover.lifted && menu.status !== PlasmaExtras.Menu.Open
        // Next to the pill. With a screen edge here, Plasma puts the tooltip on top of it.
        location: PlasmaCore.Types.Floating
        mainText: pillWindow.app.primaryText()
        subText: pillWindow.app.secondaryText()

        PillView {
            id: view

            app: pillWindow.app
            controller: pillWindow.controller
            live: pillWindow.visible && pillWindow.shown
            opacity: pillWindow.settled && pillWindow.shown && !pillWindow.replaced ? 1 : 0
        }

        PillGestures {
            anchors.fill: parent
            app: pillWindow.app
            mover: pillWindow.mover
            locked: Plasmoid.configuration.positionLocked
            onMenuRequested: {
                toolTip.hideImmediately();
                menu.openRelative();
            }
        }

        PillMenu {
            id: menu

            visualParent: toolTip
            placement: pillWindow.mover.inTopHalf ? PlasmaExtras.Menu.BottomPosedLeftAlignedPopup : PlasmaExtras.Menu.TopPosedLeftAlignedPopup
            locked: Plasmoid.configuration.positionLocked
            onConfigureRequested: pillWindow.app.openSettings()
            onLockToggled: Plasmoid.configuration.positionLocked = !Plasmoid.configuration.positionLocked
            onResetRequested: pillWindow.app.resetPosition()
        }
    }
}
