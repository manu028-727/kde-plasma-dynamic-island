import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import "../TextUtils.js" as TextUtils
import "../pill"
import "../placement"

// The window of the bubble, next to the closed island or to what has opened over it.
RestingWindow {
    id: bubbleWindow

    required property var app
    required property IslandMover mover
    readonly property var provider: app.activities.providerByKey(app.island.bubbleKey)
    // Hidden while the copy in DragWindow follows the pointer.
    property bool replaced: false

    shown: app.island.bubbleShown
    wantedPlace: app.island.bubbleRect
    takesInput: shown

    mainItem: PlasmaCore.ToolTipArea {
        id: toolTip

        width: view.width
        height: view.height
        active: bubbleWindow.shown && !bubbleWindow.mover.lifted && menu.status !== PlasmaExtras.Menu.Open
        location: PlasmaCore.Types.Floating
        mainText: TextUtils.literal(bubbleWindow.provider?.title)
        subText: TextUtils.literal(bubbleWindow.provider?.subtitle)

        BubbleView {
            id: view

            app: bubbleWindow.app
            live: bubbleWindow.visible && bubbleWindow.shown
            opacity: !bubbleWindow.settled || !bubbleWindow.shown || bubbleWindow.replaced ? 0 : Math.min(bubbleWindow.app.island.presence, bubbleWindow.app.island.shareOf(null))
        }

        BubbleGestures {
            anchors.fill: parent
            app: bubbleWindow.app
            mover: bubbleWindow.mover
            locked: Plasmoid.configuration.positionLocked
            onContainsMouseChanged: bubbleWindow.app.island.bubbleHovered = containsMouse
            onMenuRequested: {
                toolTip.hideImmediately();
                menu.openRelative();
            }
        }

        PillMenu {
            id: menu

            app: bubbleWindow.app
            visualParent: toolTip
            placement: bubbleWindow.mover.inTopHalf ? PlasmaExtras.Menu.BottomPosedLeftAlignedPopup : PlasmaExtras.Menu.TopPosedLeftAlignedPopup
        }
    }
}
