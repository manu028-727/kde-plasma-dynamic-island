import QtQuick
import QtQml
import "DeviceKind.js" as DeviceKind

// Connects and disconnects Bluetooth devices, finds new ones, and pairs them. Nothing is searched
// for unless somebody asks for it, and only for as long as they see the list.
Item {
    id: pairing

    // backends/Bluetooth.qml, or null.
    property var service: null
    property bool powered: false
    // The one that is being connected or disconnected, and the one where that went wrong.
    property string busyAddress: ""
    property string failedAddress: ""

    // ---- New ones ----

    // How many lists of devices are open. Without one, nobody searches.
    property int watchers: 0
    readonly property bool watched: watchers > 0 && powered
    property bool searching: false
    // Those that aren't paired, in the order in which they came: { name, address, icon, glyph }
    property var found: []
    // The one that is being paired. It is busy as well.
    property string pairingAddress: ""

    // It has a code to show, and Plasma has a window for that.
    signal windowWanted()

    function search() {
        if (!powered)
            return ;

        searching = true;
        failedAddress = "";
        service.startSearch();
        searchTime.restart();
        // The list may only be on its way.
        if (!watched)
            leaving.restart();

    }

    function endSearch() {
        if (!searching)
            return ;

        searching = false;
        searchTime.stop();
        service?.stopSearch();
    }

    onWatchedChanged: {
        if (watched)
            leaving.stop();
        else
            leaving.restart();
    }
    Component.onDestruction: endSearch()

    // The list may only have gone on in another window.
    Timer {
        id: leaving

        interval: 1500
        onTriggered: {
            if (pairing.watched)
                return ;

            pairing.endSearch();
            pairing.found = [];
        }
    }

    Timer {
        id: searchTime

        interval: 60000
        onTriggered: pairing.endSearch()
    }

    Binding {
        target: pairing.service
        property: "looking"
        value: pairing.searching || pairing.found.length > 0
        when: pairing.service !== null
    }

    readonly property string strangers: service?.strangers ?? "[]"

    onStrangersChanged: Qt.callLater(follow)

    function follow() {
        found = DeviceKind.follow(found, JSON.parse(strangers), searching);
    }

    // The same steps as in Plasma's own window for it. That one also shows the code that has to be
    // typed on a keyboard, which nobody would see here.
    function pair(address) {
        const device = service?.find(address);
        if (!device)
            return ;

        if (address === pairingAddress) {
            canceled = true;
            device.cancelPairing();
            return ;
        }
        if (busyAddress !== "")
            return ;

        endSearch();
        failedAddress = "";
        const glyph = DeviceKind.glyphFor(device.icon);
        if (glyph === "keyboard") {
            windowWanted();
            return ;
        }
        canceled = false;
        busyAddress = address;
        pairingAddress = address;
        device.pair().finished.connect((answer) => {
            pairingAddress = "";
            if (answer.error) {
                busyAddress = "";
                failedAddress = canceled ? "" : address;
                return ;
            }
            device.trusted = true;
            device.connectToDevice().finished.connect((answer) => {
                busyAddress = "";
                // There is often nothing to connect to on a phone or a computer.
                if (answer.error && !["phone", "tablet", "laptop"].includes(glyph))
                    failedAddress = address;

            });
        });
    }

    property bool canceled: false

    function forget(address) {
        const device = service?.find(address);
        if (device)
            service.forget(device);

    }

    function toggleDevice(address) {
        const device = service?.find(address);
        if (!device || busyAddress.length > 0)
            return ;

        failedAddress = "";
        busyAddress = address;
        const wasConnected = device.connected;
        const call = wasConnected ? device.disconnectFromDevice() : device.connectToDevice();
        call.finished.connect((answer) => {
            busyAddress = "";
            if (answer.error)
                failedAddress = address;

        });
    }

    function stateOf(device) {
        if (device.address === pairingAddress)
            return i18nc("a Bluetooth device", "Pairing…");
        if (device.address === busyAddress)
            return device.connected ? i18n("Disconnecting…") : i18n("Connecting…");
        if (device.address === failedAddress && !device.connected)
            return device.paired === false ? i18nc("a Bluetooth device", "Could not pair") : i18n("Could not connect");
        if (device.paired === false)
            return i18nc("a Bluetooth device", "Not paired yet");
        if (!device.connected)
            return i18nc("a Bluetooth device", "Not connected");
        return device.battery >= 0 ? i18n("Connected, %1%", device.battery) : i18nc("a Bluetooth device", "Connected");
    }
}
