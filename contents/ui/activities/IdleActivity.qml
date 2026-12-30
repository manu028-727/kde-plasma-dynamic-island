import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// Nothing going on: what has been chosen for that in the settings, or a pill that is just black.
ActivityProvider {
    id: provider

    required property var app
    // Nothing in it.
    property bool black: app.settings.idleMode !== "show"

    readonly property IdleThings things: IdleThings {
        app: provider.app
        left: provider.app.settings.idleLeft
        right: provider.app.settings.idleRight
        hidden: provider.black
    }

    key: "idle"
    active: true
    priority: 0
    // For the tooltip and a screen reader, whatever the pill shows.
    title: app.clock.time
    subtitle: app.power.hasBattery ? app.clock.date + ". " + app.power.description : app.clock.date
    compactText: things.text
    // As if all digits were as wide as a zero, so the pill doesn't move every minute.
    measuredText: shownText.replace(/\d/g, "0")
    // Long enough to look like an island, not like a dot.
    minimumWidth: shownText === "" ? Theme.px(92) : 0
    visualComponent: things.visual ? visual : null
    trailingWidth: things.end ? (endHasVisual ? Theme.px(16) : 0) + (endHasVisual && endText !== "" ? Theme.px(6) : 0) + (endText !== "" ? Math.ceil(endMetrics.advanceWidth) + 1 : 0) : 0
    trailingComponent: things.end ? end : null

    readonly property bool endHasVisual: things.end !== null && (things.end.ring >= 0 || things.end.picture !== "")
    readonly property string endText: things.end?.text ?? ""
    readonly property TextMetrics endMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        text: provider.endText.replace(/\d/g, "0")
    }
    readonly property Component visual: Component {
        IdleVisual {
            thing: provider.things.visual
            clock: provider.app.clock
        }
    }
    readonly property Component end: Component {
        Item {
            IdleVisual {
                visible: provider.endHasVisual
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(16)
                height: width
                thing: provider.things.end
                clock: provider.app.clock
            }

            PlasmaLabel {
                anchors.right: parent.right
                height: parent.height
                text: provider.endText
                color: Theme.textMuted
                font.pixelSize: Theme.fontBody
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
