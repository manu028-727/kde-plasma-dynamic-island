import QtQuick
import "NetworkState.js" as NetworkState

// Wired, wireless and mobile connections. The details come from nmcli, and are only fetched
// when refresh() is called.
Item {
    id: network

    required property Commands commands

    readonly property var radios: backend.item?.radios ?? null
    readonly property bool networkingEnabled: radios?.networkingEnabled ?? true
    readonly property bool wifiAvailable: radios?.wirelessHwEnabled ?? false
    readonly property bool wifiEnabled: radios?.wirelessEnabled ?? false
    readonly property var overview: NetworkState.summarize(devices, addresses, wifiNetworks, networkingEnabled, wifiEnabled && wifiAvailable, words)
    readonly property var words: ({
        "wired": i18n("Wired"),
        "wifi": i18n("Wi-Fi"),
        "mobile": i18nc("a connection over the mobile network", "Mobile"),
        "network": i18n("Network"),
        "hiddenNetwork": i18n("Hidden network"),
        "connected": i18nc("a network", "Connected"),
        "notConnected": i18nc("Wi-Fi", "Not connected"),
        "disconnected": i18nc("the network", "Disconnected"),
        "disabled": i18nc("Wi-Fi", "Disabled"),
        "offline": i18n("Offline"),
        "noConnection": i18n("No active connection"),
        "wifiDisabled": i18n("Wi-Fi disabled"),
        "networkingDisabled": i18n("Networking disabled")
    })

    property var devices: []
    property var addresses: []
    property var wifiNetworks: []

    function refresh() {
        const nmcli = "env LC_ALL=C nmcli --colors no -t -f ";
        commands.run(nmcli + "IN-USE,SSID,SIGNAL,DEVICE device wifi list --rescan no", (text) => wifiNetworks = NetworkState.parseWifi(text));
        commands.run(nmcli + "TYPE,DEVICE,STATE,CONNECTION device status", (text) => devices = NetworkState.parseDevices(text));
        commands.run(nmcli + "GENERAL.DEVICE,IP4.ADDRESS,IP6.ADDRESS device show", (text) => addresses = NetworkState.parseAddresses(text));
    }

    function toggleWifi() {
        backend.item?.handler.enableWireless(!wifiEnabled);
        refreshTimer.restart();
    }

    Timer {
        id: refreshTimer

        interval: 900
        onTriggered: network.refresh()
    }

    Optional {
        id: backend

        backend: "Network"
    }
}
