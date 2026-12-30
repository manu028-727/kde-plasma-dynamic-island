import QtQuick
import ".."
import "../theme"

Item {
    id: page

    required property var timer
    required property string symbol
    property color accent: Theme.progress

    Component.onCompleted: timer.watchers++
    Component.onDestruction: timer.watchers--

    Ring {
        id: ring

        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        y: page.timer.over ? Theme.padding : (parent.height - height) / 2
        width: page.timer.over ? Theme.px(40) : Theme.px(56)
        height: width
        thickness: Theme.px(3)
        value: page.timer.over ? 1 : page.timer.progress
        color: page.accent

        Glyph {
            anchors.centerIn: parent
            visible: page.timer.over
            name: page.symbol
            size: Theme.px(24)
            color: page.accent
        }

        PlasmaLabel {
            anchors.centerIn: parent
            visible: !page.timer.over
            text: page.timer.clock(page.timer.remaining)
            color: Theme.text
            font.pixelSize: Theme.fontBody
            font.weight: Font.DemiBold
            font.features: ({
                "tnum": 1
            })
        }
    }

    Column {
        anchors.left: ring.right
        anchors.leftMargin: Theme.px(14)
        anchors.right: page.timer.over ? parent.right : buttons.left
        anchors.rightMargin: Theme.px(10)
        anchors.verticalCenter: ring.verticalCenter
        spacing: Theme.px(1)

        PlasmaLabel {
            width: parent.width
            text: page.timer.title
            color: Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        PlasmaLabel {
            width: parent.width
            text: page.timer.detail
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
        }
    }

    Row {
        id: buttons

        visible: !page.timer.over
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(6)

        IslandButton {
            glyph: "plus"
            tooltipText: i18n("Five more minutes")
            onClicked: page.timer.addMinutes(5)
        }

        IslandButton {
            glyph: page.timer.paused ? "play" : "pause"
            tooltipText: page.timer.paused ? i18n("Resume") : i18n("Pause")
            onClicked: page.timer.togglePause()
        }

        IslandButton {
            glyph: "close"
            tooltipText: i18n("Stop the timer")
            onClicked: page.timer.stop()
        }
    }

    // When the plain one is over.
    Row {
        id: again

        readonly property real buttonWidth: (width - 2 * spacing) / 3

        visible: page.timer.over && page.timer.plain
        anchors.fill: next
        anchors.margins: 0
        spacing: next.spacing

        TextButton {
            width: again.buttonWidth
            emphasized: true
            text: i18n("Done")
            onClicked: page.timer.stop()
        }

        TextButton {
            width: again.buttonWidth
            text: i18n("5 more min")
            onClicked: page.timer.startPlain(5)
        }

        TextButton {
            width: again.buttonWidth
            text: i18n("Again, %1 min", page.timer.lengthMinutes)
            onClicked: page.timer.startPlain(page.timer.lengthMinutes)
        }
    }

    // When it is over: what next?
    Row {
        id: next

        readonly property real buttonWidth: (width - 2 * spacing) / 3

        visible: page.timer.over && !page.timer.plain
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.padding
        spacing: Theme.px(8)

        TextButton {
            width: next.buttonWidth
            emphasized: page.timer.kind !== "break"
            text: i18n("Break, %1 min", page.timer.breakMinutes)
            onClicked: page.timer.start("break")
        }

        TextButton {
            width: next.buttonWidth
            emphasized: page.timer.kind === "break"
            text: i18n("Focus, %1 min", page.timer.focusMinutes)
            onClicked: page.timer.start("focus")
        }

        TextButton {
            width: next.buttonWidth
            text: i18n("Done")
            onClicked: page.timer.stop()
        }
    }
}
