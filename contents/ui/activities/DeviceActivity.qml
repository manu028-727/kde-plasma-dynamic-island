import QtQuick
import ".."
import "../theme"

// A phone or another computer, opened from its tile. Only there while it is open.
ActivityProvider {
    id: provider

    required property var app
    readonly property var kdeConnect: app.kdeConnect
    readonly property var device: kdeConnect.deviceById(app.shownDevice)
    readonly property int commandRows: device?.reachable ? Math.min(2, Math.ceil(device.commands.length / 3)) : 0
    readonly property int buttonHeight: Math.max(Theme.px(30), Theme.line(17) + Theme.px(10))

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
    expandedSize: Qt.size(Theme.px(360), Theme.px(92) + (device?.reachable ? Theme.px(48) + Theme.line(16) + Theme.px(14) : Theme.line(34) + Theme.px(8)) + commandRows * (buttonHeight + Theme.px(8)))
    expandedComponent: Component {
        DeviceExpanded {
            app: provider.app
            buttonHeight: provider.buttonHeight
        }
    }
}
