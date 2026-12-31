import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

// The Wi-Fi networks that can be reached, and those that are set up. Only there while a list of
// them is open. What is done with them goes through the handler of Network.qml, which stays: a
// window that it opens may still be there when the list is long closed.
QtObject {
    id: nearby

    // { name, ssid, signal, security, state, connectionPath, devicePath, specificPath, uuid }
    property var networks: []

    // What the numbers mean, as words that NetworkState.js knows.
    function securityOf(type) {
        const kinds = PlasmaNM.Enums;
        // Plasma doesn't know the security of a network without one until it hears from it again.
        // The numbers of its words have changed, but it has always been the one below 0.
        if (type < 0 || type === kinds.UnknownSecurity || type === kinds.NoneSecurity || kinds.OWE !== undefined && type === kinds.OWE)
            return "none";
        if (type === kinds.StaticWep)
            return "wep";
        if (type === kinds.WpaPsk || type === kinds.Wpa2Psk)
            return "wpa";
        if (kinds.SAE !== undefined && type === kinds.SAE)
            return "sae";
        // With a user name, or something newer than this.
        return "other";
    }

    function stateOf(state) {
        const kinds = PlasmaNM.Enums;
        return state === kinds.Activated ? "connected" : state === kinds.Activating ? "connecting" : state === kinds.Deactivating ? "disconnecting" : "";
    }

    function read() {
        const all = [];
        for (let i = 0; i < rows.count; ++i) {
            const row = rows.objectAt(i);
            if (row?.wireless)
                all.push({
                    "name": row.name,
                    "ssid": row.ssid || row.name,
                    "signal": row.signal,
                    "security": nearby.securityOf(row.security),
                    "state": nearby.stateOf(row.connection),
                    "connectionPath": row.connectionPath,
                    "devicePath": row.devicePath,
                    "specificPath": row.specificPath,
                    "uuid": row.uuid
                });

        }
        networks = all;
    }

    readonly property Instantiator rows: Instantiator {
        model: PlasmaNM.AppletProxyModel {
            sourceModel: PlasmaNM.NetworkModel {
            }
        }

        delegate: QtObject {
            required property var model
            readonly property bool wireless: model.Type === PlasmaNM.Enums.Wireless
            readonly property string name: model.ItemUniqueName ?? ""
            readonly property string ssid: model.Ssid ?? ""
            readonly property int signal: model.Signal ?? 0
            readonly property int security: model.SecurityType ?? 0
            readonly property int connection: model.ConnectionState ?? 0
            readonly property string connectionPath: model.ConnectionPath ?? ""
            readonly property string devicePath: model.DevicePath ?? ""
            readonly property string specificPath: model.SpecificPath ?? ""
            readonly property string uuid: model.Uuid ?? ""
            readonly property string all: [name, ssid, signal, security, connection, connectionPath, devicePath, specificPath, uuid].join("|")

            onAllChanged: Qt.callLater(nearby.read)
        }

        onObjectAdded: Qt.callLater(nearby.read)
        onObjectRemoved: Qt.callLater(nearby.read)
    }
}
