import QtQuick
import ".."
import "../theme"
import "../system/DeviceKind.js" as DeviceKind

// One device of KDE Connect: its battery, and what can be done with it.
Item {
    id: page

    required property var app
    // What plays on it.
    required property var media
    required property int buttonHeight
    readonly property var kdeConnect: app.kdeConnect
    readonly property var current: kdeConnect.deviceById(app.shownDevice)
    readonly property bool there: device?.reachable ?? false
    readonly property int charge: device ? kdeConnect.chargeOf(device) : -1
    // Kept while the view fades out.
    property var device: app.kdeConnect.deviceById(app.shownDevice)
    // What has just been done with it, for a moment.
    property string done: ""

    function keep() {
        if (current)
            device = current;

    }

    onCurrentChanged: keep()
    // A screen reader doesn't notice that the buttons are gone, or back.
    onThereChanged: {
        coming = there && opened;
        Qt.callLater(makeRoom);
        if (opened && device)
            app.say([device.name, there ? kdeConnect.stateOf(device) : i18nc("a phone", "Not in reach")]);

    }
    property bool opened: false

    Component.onCompleted: {
        keep();
        keepParts();
        // The island is on its way to a larger window.
        coming = there && !hasRoom;
        opened = true;
        Qt.callLater(settle);
    }

    // What it can do changes when it comes or goes. New parts wait until the island is large
    // enough for them, and old ones fade.
    readonly property bool hasRoom: !app.island || app.island.view !== "device" || app.island.shape.height >= app.island.rectOf("device").height - 6
    // It has come back, but there is no room for its parts yet.
    property bool coming: false
    readonly property bool partsShown: there && !coming
    property bool settled: false

    onHasRoomChanged: Qt.callLater(makeRoom)

    function makeRoom() {
        if (hasRoom)
            coming = false;

    }

    property var shownActions: []
    property var shownCommands: []

    function settle() {
        settled = true;
    }

    function keepParts() {
        if (!there)
            return ;

        shownActions = actions;
        shownCommands = device.commands.slice(0, 6);
    }

    readonly property var commandList: there ? device.commands : []

    onActionsChanged: keepParts()
    onCommandListChanged: keepParts()

    component Fade: NumberAnimation {
        duration: Theme.quickDuration
    }

    readonly property var actions: !there ? [] : [
        {
            "glyph": "file",
            "text": i18n("Send files"),
            "shown": device.canSend && kdeConnect.canChoose,
            "run": () => kdeConnect.chooseFiles(device.deviceId)
        },
        {
            "glyph": "clipboard",
            "text": i18n("Clipboard"),
            "hint": i18n("Send the clipboard"),
            "shown": device.canSendClipboard,
            "run": () => device.sendClipboard(),
            "done": i18n("The clipboard was sent")
        },
        {
            "glyph": "bell",
            "text": i18n("Ring"),
            "hint": i18n("Ring device"),
            "shown": device.canRing,
            "run": () => device.ring(),
            "done": i18n("It was asked to ring")
        },
        {
            "glyph": "folder",
            "text": i18n("Its files"),
            "hint": i18n("Open its files"),
            "shown": device.hasFiles,
            "run": () => device.openFiles()
        },
        {
            "glyph": "message",
            "text": i18n("Ping"),
            "hint": i18n("Ping device"),
            "shown": device.canPing,
            "run": () => device.ping(),
            "done": i18n("A ping was sent")
        }
    ].filter((action) => action.shown)

    function perform(action) {
        if (!there)
            return ;

        action.run();
        if (!action.done)
            return ;

        done = action.done;
        doneTimer.restart();
        app.say([done]);
    }

    Timer {
        id: doneTimer

        interval: 2500
        onTriggered: page.done = ""
    }

    // To the list, or the control center.
    IslandButton {
        id: back

        // It stays while the view fades out.
        property bool wanted: false

        Component.onCompleted: wanted = (page.app.island?.interrupted ?? []).length > 0
        visible: wanted
        x: Theme.px(10)
        anchors.verticalCenter: ring.verticalCenter
        glyph: "back"
        bare: true
        tooltipText: i18n("Back")
        onClicked: page.app.island.goBack()
    }

    Ring {
        id: ring

        x: Theme.padding + (back.wanted ? Theme.px(32) : 0)
        y: Theme.padding
        width: Theme.px(60)
        height: width
        thickness: Theme.px(4)
        value: page.charge >= 0 ? page.charge / 100 : 0
        color: !page.there ? Theme.textFaint : page.charge <= 15 && !page.device.charging ? Theme.coral : page.device.charging ? Theme.mint : Theme.progress

        Glyph {
            anchors.centerIn: parent
            name: DeviceKind.glyph(page.device?.type ?? "")
            size: Theme.px(26)
            color: page.there ? Theme.text : Theme.textMuted
        }

        // It is charging.
        Rectangle {
            visible: page.there && page.device.charging
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: Theme.px(20)
            height: width
            radius: width / 2
            color: Theme.island

            Glyph {
                anchors.centerIn: parent
                name: "bolt"
                size: Theme.px(14)
                color: Theme.mint
            }
        }
    }

    Column {
        anchors.left: ring.right
        anchors.leftMargin: Theme.px(14)
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: ring.verticalCenter
        spacing: Theme.px(2)

        PlasmaLabel {
            width: parent.width
            text: page.device?.name ?? ""
            textFormat: Text.PlainText
            color: Theme.text
            font.pixelSize: Theme.fontLarge
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            text: page.done || (page.device ? page.kdeConnect.stateOf(page.device) : "")
            color: page.done ? Theme.mint : Theme.textMuted
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    // Nothing can be done with it now, but it isn't broken either.
    PlasmaLabel {
        visible: opacity > 0
        opacity: page.there ? 0 : 1

        Behavior on opacity {
            enabled: page.settled

            Fade {
            }
        }

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        y: Theme.px(88)
        text: DeviceKind.isMobile(page.device?.type ?? "") ? i18n("It isn't in reach. Open KDE Connect on it, and it shows up here by itself.") : i18n("It isn't in reach. It may be switched off, or in another network.")
        color: Theme.textSoft
        font.pixelSize: Theme.fontBody
        wrapMode: Text.Wrap
    }

    Row {
        id: buttons

        visible: opacity > 0
        opacity: page.partsShown ? 1 : 0

        Behavior on opacity {
            enabled: page.settled

            Fade {
            }
        }

        x: Theme.padding
        y: Theme.px(90)
        width: parent.width - 2 * Theme.padding

        Repeater {
            model: page.shownActions.length

            Item {
                id: slot

                required property int index
                readonly property var action: page.shownActions[index] ?? null

                width: buttons.width / Math.max(1, page.shownActions.length)
                height: Theme.px(44) + Theme.line(16)

                IslandButton {
                    id: round

                    anchors.horizontalCenter: parent.horizontalCenter
                    size: Theme.px(40)
                    glyph: slot.action?.glyph ?? ""
                    tooltipText: slot.action?.hint ?? slot.action?.text ?? ""
                    onClicked: page.perform(slot.action)
                }

                PlasmaLabel {
                    anchors.top: round.bottom
                    anchors.topMargin: Theme.px(4)
                    width: parent.width
                    text: slot.action?.text ?? ""
                    Accessible.ignored: true
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }
        }
    }

    DevicePlayer {
        id: player

        // It stays while the view fades out.
        property bool wanted: false
        readonly property bool plays: page.media.active

        function keep() {
            if (page.current)
                wanted = plays;

        }

        onPlaysChanged: keep()
        Component.onCompleted: keep()
        visible: opacity > 0
        opacity: page.partsShown && wanted && !arriving ? 1 : 0

        // Only a new one has to wait.
        property bool arriving: false

        onWantedChanged: {
            arriving = wanted && (page.settled || !page.hasRoom);
            Qt.callLater(makeRoom);
        }

        function makeRoom() {
            if (page.hasRoom)
                arriving = false;

        }

        Connections {
            function onHasRoomChanged() {
                Qt.callLater(player.makeRoom);
            }

            target: page
        }

        Behavior on opacity {
            enabled: page.settled

            Fade {
            }
        }

        x: Theme.padding
        y: buttons.y + Theme.px(54) + Theme.line(16)
        width: parent.width - 2 * Theme.padding
        height: Theme.px(56)
        media: page.media
    }

    // What was set up on the other computer.
    Flow {
        id: commands

        readonly property var list: page.shownCommands

        visible: list.length > 0 && opacity > 0
        opacity: page.partsShown ? 1 : 0

        Behavior on opacity {
            enabled: page.settled

            Fade {
            }
        }

        x: Theme.padding
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.px(14)
        width: parent.width - 2 * Theme.padding
        spacing: Theme.px(8)

        Repeater {
            model: commands.list

            TextButton {
                required property var modelData

                width: (commands.width - 2 * commands.spacing) / 3
                height: page.buttonHeight
                text: modelData.name
                onClicked: page.perform({
                    "run": () => page.device.run(modelData.key),
                    "done": i18n("%1 was started", modelData.name)
                })
            }
        }
    }
}
