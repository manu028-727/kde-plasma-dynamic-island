import QtQuick
import ".."
import "../controlcenter"
import "../pill"
import "../theme"

// The island as it is right now, drawn in one of the stage windows. Everything in it has its
// final place on the desktop from the start; the shape opens around it.
Item {
    id: surface

    required property var app
    required property var stage
    readonly property IslandState island: app.island
    readonly property IslandShape shape: island.shape

    readonly property bool inFront: island.front > 0 && island.stages[island.front - 1] === stage

    // What has opened, or is about to.
    readonly property var shown: app.activities.providerByKey(island.goal)
    // For a screen reader. Not a binding: a countdown in it would be read out every second. All
    // in one, because Orca reads a description twice.
    property string spokenName: i18n("Dynamic Island")

    function describe() {
        if (island.goal === "control")
            spokenName = app.layout.editing ? i18n("Edit tiles") : i18n("Control center");
        else
            spokenName = [shown?.title, shown?.subtitle].filter((text) => text).join(". ") || i18n("Dynamic Island");
    }

    Component.onCompleted: {
        describe();
        takeViews();
    }

    Connections {
        function onGoalChanged() {
            surface.describe();
        }

        target: surface.island
    }

    Connections {
        function onEditingChanged() {
            surface.describe();
        }

        target: surface.app.layout
    }

    Connections {
        function onOpened() {
            surface.describe();
        }

        target: surface.app.turns
    }

    // What a notification says comes a moment after its turn has begun.
    Connections {
        function onTurned() {
            surface.describe();
        }

        target: surface.app.activities.providerByKey("notice")
    }

    focus: true
    Accessible.role: Accessible.Grouping
    Accessible.name: spokenName
    // The bubble has a window of its own, which the Tab key alone doesn't reach.
    Keys.onPressed: (event) => {
        if (event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab || !(event.modifiers & Qt.ControlModifier) || !island.bubbleShown)
            return ;

        island.clickBubble();
        app.say([shown?.title ?? "", shown?.subtitle ?? ""]);
        event.accepted = true;
    }
    Keys.onDeletePressed: {
        if (shown?.dismissable)
            shown.dismiss();

    }
    Keys.onEscapePressed: {
        if (app.tileDrag.busy)
            app.tileDrag.reset();
        else if (app.layout.editing)
            app.layout.goBack();
        else if (app.activities.keepsTime(island.goal) || island.interrupted.includes("control"))
            island.goBack();
        else
            island.close();
    }

    SplitShape {
        // Its outline is a frame behind when it has just changed. So it is always there, too faint
        // to be seen, and takes over with the picture that it already has.
        visible: surface.stage.bubble && Math.abs(outline.height - Theme.pillHeight) < 2
        opacity: outline.splitting ? 1 : 0.004
        x: outline.x
        y: outline.y
        width: outline.width
        height: outline.height
        way: surface.island.bubble.apart * (surface.island.bubbleSize + Theme.bubbleGap)
        toTheLeft: surface.island.bubbleSide === "left"
    }

    // Below the outline, so that it comes out from under it.
    BubbleView {
        id: bubble

        readonly property rect place: surface.island.bubbleRectFor(Qt.rect(surface.shape.left, surface.shape.top, surface.shape.width, surface.shape.height), surface.island.bubble.apart)

        // An open view has rounder corners than the bubble, which would peek out of them. So it
        // starts further inside.
        readonly property real inside: Math.max(0, 1 - surface.island.bubble.apart) * Math.max(0, outline.radius - width / 2)

        visible: surface.stage.bubble && surface.island.bubbleKey !== "" && surface.island.bubble.apart > 0
        x: place.x - surface.stage.area.x + (surface.island.bubbleSide === "left" ? inside : -inside)
        y: place.y - surface.stage.area.y
        app: surface.app
        live: visible
        filled: !outline.splitting
        contentOpacity: Math.max(0, Math.min(1, (surface.island.bubble.apart - 0.3) / 0.4)) * (1 - surface.island.trade.share)
    }

    Rectangle {
        id: outline

        // The pill and the bubble still hold on to each other. An open view has no neck.
        readonly property bool splitting: surface.stage.bubble && surface.island.bubble.apart > 0 && surface.island.bubble.apart < 1 && Math.abs(height - Theme.pillHeight) < 2

        x: surface.shape.left - surface.stage.area.x
        y: surface.shape.top - surface.stage.area.y
        width: surface.shape.width
        height: surface.shape.height
        radius: Math.min(height / 2, surface.shape.corner)
        color: splitting ? "transparent" : Theme.island
        border.color: Theme.islandEdge
        border.width: splitting ? 0 : 1

        SwipeArea {
            anchors.fill: parent
            app: surface.app
            onClicked: {
                // Close to the edge, while the tiles are arranged: that isn't meant to end it.
                if (!swiped && !surface.app.layout.editing)
                    surface.island.click();
            }
            // The control center scrolls itself, and in a list nobody means the volume.
            onWheel: (wheel) => {
                if (surface.island.inControls)
                    wheel.accepted = false;
                else
                    volumeWheel.scroll(wheel);
            }
        }

        DropCatcher {
            anchors.fill: parent
            outbox: surface.app.outbox
        }

        VolumeWheel {
            id: volumeWheel

            onStep: (up, small) => surface.app.audio.step(up, small)
        }

        // The pointer may have left just when this window took over from another one. Then neither
        // of them hears of it, and the island would wait for it forever.
        Timer {
            interval: 400
            running: surface.inFront
            onTriggered: surface.island.hovered = pointer.hovered
        }

        HoverHandler {
            id: pointer

            // Not when the window goes and another one goes on.
            onHoveredChanged: {
                if (hovered || surface.inFront)
                    surface.island.hovered = hovered;

            }
        }

        // Clips the content to a rectangle that stays clear of the round corners.
        Item {
            id: opening

            anchors.fill: parent
            anchors.margins: Math.ceil(outline.radius * 0.3)
            clip: true

            // Moves against the outline, so what is in it keeps still.
            Item {
                x: -outline.x - opening.x - surface.stage.area.x
                y: -outline.y - opening.y - surface.stage.area.y

                Fader {
                    // While only the pill changes its width, what is in it moves along with its
                    // edge. Otherwise it is where the pill will be, or has been.
                    x: surface.stage.onlyPill ? surface.shape.left : surface.island.pillRect.x
                    y: surface.island.pillRect.y
                    width: surface.island.pillRect.width
                    height: surface.island.pillRect.height
                    shown: surface.island.view === "pill"
                    warm: surface.island.nextView === "pill"

                    PillFace {
                        anchors.fill: parent
                        app: surface.app
                        live: parent.visible
                        seen: parent.presence > 0
                        end: surface.stage.onlyPill ? surface.shape.width : width
                        pictureOpacity: 1 - surface.island.trade.share
                        arrival: surface.island.trade.active && surface.island.pillKey === surface.island.trade.toPill ? surface.island.trade.arrival : 1
                    }
                }

                Repeater {
                    model: pages

                    Fader {
                        id: page

                        required property string name
                        readonly property rect place: surface.island.rectOf(name)
                        readonly property real swipe: surface.app.activities.providerByKey(name)?.dismissable ? surface.island.swipe : 0

                        readonly property bool resizing: surface.island.resizing && surface.island.view === name

                        x: (resizing ? surface.shape.left : place.x) + swipe
                        y: resizing ? surface.shape.top : place.y
                        width: resizing ? surface.shape.width : place.width
                        height: resizing ? surface.shape.height : place.height
                        delay: surface.island.contentDelay
                        leaveDuration: surface.island.leaveDuration
                        warm: surface.island.nextView === name
                        shown: surface.island.visibleView === name
                        focus: shown
                        opacity: Math.max(faint, presence * (1 - Math.min(1, Math.abs(swipe) / width)))

                        Loader {
                            anchors.fill: parent
                            focus: true
                            sourceComponent: page.name === "control" ? controlCenter : surface.app.activities.providerByKey(page.name)?.expandedComponent ?? null
                        }
                    }
                }
            }
        }
    }

    // At the bottom of the screen, there is a button where the pill has been.
    MouseArea {
        enabled: surface.island.awaitsSecondClick
        anchors.fill: outline
        onClicked: surface.island.click()
    }

    Loader {
        x: outline.x
        y: bubble.y
        width: outline.width
        height: Theme.pillHeight
        opacity: surface.island.trade.presence
        active: surface.stage.bubble && surface.island.trade.active
        sourceComponent: TradingPictures {
            app: surface.app
        }
    }

    // What this window can show. Not the list itself as the model: with every change, all of it
    // would be built again.
    ListModel {
        id: pages
    }

    function takeViews() {
        for (let i = pages.count - 1; i >= 0; --i) {
            if (!stage.views.includes(pages.get(i).name))
                pages.remove(i);

        }
        const there = [];
        for (let i = 0; i < pages.count; ++i)
            there.push(pages.get(i).name);
        stage.views.filter((name) => !there.includes(name)).forEach((name) => pages.append({ "name": name }));
    }

    Connections {
        function onViewsChanged() {
            surface.takeViews();
        }

        target: surface.stage
    }

    Component {
        id: controlCenter

        ControlCenterPage {
            app: surface.app
            leading: surface.inFront
        }
    }
}
