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
        "networkingDisabled": i18n("Networking disabled"),
        "percent": (value) => i18nc("a percentage", "%1%", value)
    })

    property var devices: []
    property var addresses: []
    property var wifiNetworks: []
    // Those that are set up: { name, uuid, active }
    property var vpns: []
    // The one that is being connected or disconnected, and the one where that went wrong.
    property string busyVpn: ""
    property string failedVpn: ""

    function toggleVpn(vpn) {
        if (busyVpn.length > 0)
            return ;

        failedVpn = "";
        busyVpn = vpn.uuid;
        const how = vpn.active ? "down" : "up";
        commands.run("env LC_ALL=C nmcli --wait 30 connection " + how + " uuid " + vpn.uuid + " >/dev/null 2>&1 && echo done", (text) => {
            busyVpn = "";
            if (!text.includes("done"))
                failedVpn = vpn.uuid;

            refresh();
        });
    }

    // Briefly: for a list that shows that it is a VPN.
    function stateOfVpn(vpn, briefly) {
        if (vpn.uuid === busyVpn)
            return vpn.active ? i18n("Disconnecting…") : i18n("Connecting…");
        if (vpn.uuid === failedVpn && !vpn.active)
            return i18n("Could not connect");
        if (briefly)
            return vpn.active ? words.connected : words.notConnected;
        return vpn.active ? i18nc("a VPN", "VPN, connected") : i18nc("a VPN", "VPN, not connected");
    }

    function refresh() {
        const nmcli = "env LC_ALL=C nmcli --colors no -t -f ";
        commands.run(nmcli + "IN-USE,SSID,SIGNAL,DEVICE device wifi list --rescan no", (text) => wifiNetworks = NetworkState.parseWifi(text));
        commands.run(nmcli + "TYPE,DEVICE,STATE,CONNECTION device status", (text) => devices = NetworkState.parseDevices(text));
        commands.run(nmcli + "GENERAL.DEVICE,IP4.ADDRESS,IP6.ADDRESS device show", (text) => addresses = NetworkState.parseAddresses(text));
        commands.run(nmcli + "NAME,UUID,TYPE,ACTIVE connection show", (text) => vpns = NetworkState.parseVpns(text));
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
