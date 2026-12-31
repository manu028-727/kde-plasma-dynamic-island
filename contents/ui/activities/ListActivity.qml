import QtQuick
import ".."
import "../controlcenter"
import "../system/NotificationRules.js" as Rules
import "../theme"

// One of the lists of the control center in a view of its own, opened from its tile where that is
// too small for it. Only there while it is open.
ActivityProvider {
    id: provider

    required property var app
    readonly property string shown: app.shownList
    readonly property int rowHeight: shown === "notifications" ? Theme.messageRowHeight + Theme.line(15) : shown === "kdeConnect" ? Theme.deviceRowHeight : Theme.rowHeight
    readonly property int most: 8

    // How many rows it will have. Later on, the list says so itself.
    function countOf(id) {
        if (id === "wifiDevices")
            return Math.max(app.network.overview.connections.length, app.network.nearby.length) + app.network.vpns.length;
        if (id === "bluetoothDiscovery")
            return app.bluetooth.powered ? app.bluetooth.paired.length + app.bluetooth.found.length : 0;
        if (id === "batteryStatus")
            return app.batteries.all.length;
        if (id === "soundOutput")
            return app.audio.outputs.length;
        if (id === "appVolumes")
            return app.audio.streams.length;
        if (id === "kdeConnect")
            return app.kdeConnect.devices.length;
        if (id === "notifications")
            return Rules.groups(app.notifications.kept, app.notifications.isNew).length;

        return 0;
    }

    key: "list"
    active: shown !== ""
    priority: 40
    title: app.layout.names[shown] ?? ""
    // The heading, and the rows as ListTile.qml has them, or the words that there are none. Where
    // there are more, half a row shows that it goes on.
    expandedSize: Qt.size(Theme.px(380), Theme.px(34) + 2 * Theme.tilePadding + Theme.px(12) + (app.listRows > 0 ? Math.min(most, app.listRows) * (rowHeight + Theme.px(4)) + (app.listRows > most ? Math.round(rowHeight / 2) : 0) : Theme.px(64)))
    expandedComponent: Component {
        Item {
            id: page

            // It stays while the view fades out, so it isn't bound to that.
            property string kept: ""

            Component.onCompleted: kept = provider.shown

            Connections {
                function onShownChanged() {
                    if (provider.shown !== "")
                        page.kept = provider.shown;

                }

                target: provider
            }

            Loader {
                anchors.fill: parent
                anchors.margins: Theme.px(4)
                active: page.kept !== ""
                sourceComponent: ModuleTile {
                    app: provider.app
                    moduleId: page.kept
                    opened: true
                }
            }
        }
    }
}
