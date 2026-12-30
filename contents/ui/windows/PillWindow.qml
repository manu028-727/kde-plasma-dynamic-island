import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import ".."
import "../TextUtils.js" as TextUtils
import "../pill"
import "../placement"

// The window of the closed island.
RestingWindow {
    id: pillWindow

    required property var app
    required property IslandMover mover
    // Off while it is open. Not while the pill only changes its width.
    property bool listens: true
    // Hidden while the copy in DragWindow follows the pointer. This window stays where it is
    // until the drop, because positions measured from a window that moves would jitter.
    property bool replaced: false

    wantedPlace: app.island.pillRect
    takesInput: listens
    // Not in front of what is opening.
    onListensChanged: {
        if (!listens)
            toolTip.hideImmediately();

    }

    mainItem: PlasmaCore.ToolTipArea {
        id: toolTip

        width: view.width
        height: view.height
        active: pillWindow.listens && !pillWindow.mover.lifted && menu.status !== PlasmaExtras.Menu.Open
        // Next to the pill. With a screen edge here, Plasma puts the tooltip on top of it.
        location: PlasmaCore.Types.Floating
        mainText: TextUtils.literal(pillWindow.app.activities.title)
        subText: TextUtils.literal([pillWindow.app.activities.subtitle, pillWindow.app.unreadText, pillWindow.app.cameraShown ? pillWindow.app.camera.description : "", pillWindow.app.microphoneShown ? pillWindow.app.microphone.description : ""].filter((line) => line.length > 0).join("\n"))

        PillView {
            id: view

            app: pillWindow.app
            width: pillWindow.place.width
            live: pillWindow.visible && pillWindow.shown
            opacity: !pillWindow.settled || !pillWindow.shown || pillWindow.replaced ? 0 : Math.min(pillWindow.app.island.presence, pillWindow.app.island.shareOf(null))
        }

        // Here, because this window is always there.
        ArtColor {
            source: pillWindow.app.media.artwork
            onPicked: (accent) => pillWindow.app.media.artworkColor = accent
        }

        PillGestures {
            anchors.fill: parent
            app: pillWindow.app
            mover: pillWindow.mover
            locked: Plasmoid.configuration.positionLocked
            onContainsMouseChanged: pillWindow.app.pointedAt = containsMouse
            onMenuRequested: {
                toolTip.hideImmediately();
                menu.openRelative();
            }
        }

        DropCatcher {
            anchors.fill: parent
            outbox: pillWindow.app.outbox
        }

        PillMenu {
            id: menu

            app: pillWindow.app
            visualParent: toolTip
            placement: pillWindow.mover.inTopHalf ? PlasmaExtras.Menu.BottomPosedLeftAlignedPopup : PlasmaExtras.Menu.TopPosedLeftAlignedPopup
        }
    }
}
