import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../system"
import "../theme"

// A phone or another computer, opened from its tile. Only there while it is open.
ActivityProvider {
    id: provider

    required property var app
    readonly property var kdeConnect: app.kdeConnect
    readonly property var device: kdeConnect.deviceById(app.shownDevice)
    readonly property int commandRows: device?.reachable ? Math.min(2, Math.ceil(device.commands.length / 3)) : 0
    readonly property int buttonHeight: Math.max(Theme.px(30), Theme.line(17) + Theme.px(10))

    // Five buttons next to each other, with their names below. In some languages, these are long.
    readonly property real widestLabel: Math.max(...[i18n("Send files"), i18n("Clipboard"), i18n("Its files")].map((text) => labelMetrics.advanceWidth(text)))
    readonly property FontMetrics labelMetrics: FontMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontSmall
    }

    readonly property bool plays: (device?.reachable ?? false) && media.active

    // Its music and videos are only shown here and in its tile, not in the pill.
    readonly property Media media: Media {
        remote: true
        device: provider.device?.name ?? ""
        deviceNames: provider.kdeConnect.names
        // There is no progress in the view.
        watched: false
    }

    key: "device"
    active: device !== null
    priority: 40
    title: device?.name ?? ""
    subtitle: device ? kdeConnect.stateOf(device) : ""
    visualComponent: Component {
        Item {
            Glyph {
                anchors.centerIn: parent
                name: "phone"
                size: Theme.px(17)
                color: Theme.text
            }
        }
    }
    expandedSize: Qt.size(Math.max(Theme.px(360), Math.min(Theme.px(420), 5 * widestLabel + 2 * Theme.padding)), Theme.px(92) + (device?.reachable ? Theme.px(48) + Theme.line(16) + Theme.px(14) : Theme.line(34) + Theme.px(8)) + (plays ? Theme.px(60) : 0) + commandRows * (buttonHeight + Theme.px(8)))
    expandedComponent: Component {
        DeviceExpanded {
            app: provider.app
            media: provider.media
            buttonHeight: provider.buttonHeight
        }
    }
}
