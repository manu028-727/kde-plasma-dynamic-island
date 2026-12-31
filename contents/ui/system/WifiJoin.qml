import QtQuick

// Connects to a Wi-Fi network nearby, asks for its password if there has to be one, and says how
// it goes. Plasma's network management does the work.
Item {
    id: join

    // Plasma's, or null.
    property var handler: null
    // From NetworkState.nearbyFrom().
    property var nearby: []
    // By their names: the one that waits for its password, the one that is being connected or
    // disconnected, and the one where that went wrong.
    property string asking: ""
    // What has been typed so far. Here, because the list may go on in another window.
    property string typed: ""
    property string busy: ""
    property string failed: ""
    // It failed with the password that was typed here, which the system has kept all the same.
    property bool refused: false

    onAskingChanged: typed = ""
    // A window of Plasma's is about to open.
    signal windowOpened()
    // It has worked, or not.
    signal settled()

    // Nobody sees the list any more.
    function reset() {
        asking = "";
        failed = "";
    }

    // A click on one of them.
    function choose(one) {
        if (busy !== "")
            return ;

        const again = refused && failed === one.ssid;
        failed = "";
        if (one.state === "connected") {
            wanted = false;
            busy = one.ssid;
            handler.deactivateConnection(one.connectionPath, one.devicePath);
            patience.restart();
        } else if (one.known && !again || one.security === "none") {
            connect(one, "");
        } else if (one.security === "other") {
            // It wants more than a password. Plasma has a window for that.
            handler.addAndActivateConnection(one.devicePath, one.specificPath);
            windowOpened();
        } else {
            asking = asking === one.ssid ? "" : one.ssid;
        }
    }

    // The password goes straight to the system, and is not kept here.
    function connect(one, password) {
        if (busy !== "" || !handler)
            return ;

        asking = "";
        failed = "";
        begun = false;
        wanted = true;
        busy = one.ssid;
        refused = password !== "";
        if (password !== "") {
            // The one with the wrong password goes.
            if (one.known)
                handler.removeConnection(one.connectionPath);

            handler.addAndActivateConnection(one.devicePath, one.specificPath, password);
        } else if (one.known) {
            handler.activateConnection(one.connectionPath, one.devicePath, one.specificPath);
        } else {
            handler.addAndActivateConnection(one.devicePath, one.specificPath);
        }
        patience.restart();
    }

    function forget(one) {
        failed = "";
        handler?.removeConnection(one.connectionPath);
    }

    // Whether it is to be connected, or disconnected.
    property bool wanted: false
    // It has really tried. Before that, being without a connection doesn't mean that it failed.
    property bool begun: false
    readonly property string busyState: busy === "" ? "" : nearby.find((one) => one.ssid === busy)?.state ?? ""

    onBusyStateChanged: {
        if (busyState === "connecting")
            begun = true;

        // Afterwards, because what it does changes the state itself.
        Qt.callLater(follow);
    }

    function follow() {
        if (busy === "")
            return ;

        if (wanted ? busyState === "connected" : busyState === "")
            settle(false);
        else if (wanted && begun && busyState === "")
            settle(true);
    }

    function settle(wrong) {
        patience.stop();
        failed = wrong ? busy : "";
        busy = "";
        begun = false;
        settled();
    }

    // Longer than the system itself tries.
    Timer {
        id: patience

        interval: 50000
        onTriggered: join.settle(join.wanted)
    }

    function stateOf(one) {
        if (one.ssid === busy)
            return wanted ? i18n("Connecting…") : i18n("Disconnecting…");
        if (one.state === "connecting")
            return i18n("Connecting…");
        if (one.state === "connected")
            return i18n("Connected, %1%", one.signal);
        if (one.ssid === failed)
            return i18n("Could not connect");
        if (one.known)
            return i18nc("a Wi-Fi network", "Known");
        if (one.security === "none")
            return i18nc("a Wi-Fi network", "Without a password");
        return one.security === "other" ? i18nc("a Wi-Fi network", "With a user name") : i18nc("a Wi-Fi network", "With a password");
    }
}
