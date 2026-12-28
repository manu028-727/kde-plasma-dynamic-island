import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// Nothing going on: the time, and the battery or the date.
ActivityProvider {
    id: provider

    required property var app

    key: "idle"
    active: true
    priority: 0
    title: app.clock.time
    subtitle: app.power.hasBattery ? app.clock.date + ". " + app.power.description : app.clock.date
    trailingWidth: Math.ceil(trailingMetrics.advanceWidth) + 1 + (app.power.hasBattery ? 22 : 0)
    trailingComponent: app.power.hasBattery ? battery : date

    readonly property TextMetrics trailingMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        text: provider.app.power.hasBattery ? provider.app.power.percent + "%" : provider.app.clock.date
    }
    readonly property Component date: Component {
        PlasmaLabel {
            text: provider.app.clock.date
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            verticalAlignment: Text.AlignVCenter
        }
    }
    readonly property Component battery: Component {
        Item {
            readonly property var power: provider.app.power

            Ring {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                value: parent.power.percent / 100
                color: parent.power.low ? Theme.coral : Theme.mint

                Glyph {
                    anchors.centerIn: parent
                    visible: parent.parent.power.pluggedIn
                    name: "bolt"
                    size: 9
                    color: Theme.mint
                }
            }

            PlasmaLabel {
                anchors.right: parent.right
                height: parent.height
                text: parent.power.percent + "%"
                color: Theme.textMuted
                font.pixelSize: Theme.fontBody
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
