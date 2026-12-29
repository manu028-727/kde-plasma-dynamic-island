import QtQuick
import "KdeConnectCli.js" as KdeConnectCli

// One device of KDE Connect where its QML module is missing: only what its command can do. The
// same properties as backends/DeviceLink.qml.
QtObject {
    id: device

    required property Commands runner
    required property string deviceId
    property string name: ""
    property bool reachable: false
    property bool paired: false
    readonly property string type: ""
    readonly property int charge: -1
    readonly property bool charging: false
    readonly property bool canPing: reachable && paired
    readonly property bool canRing: canPing
    readonly property bool canSend: canPing
    readonly property bool canSendClipboard: canPing
    readonly property bool hasFiles: false
    readonly property var commands: []

    function call(option) {
        if (deviceId.length > 0)
            runner.run("kdeconnect-cli --device " + KdeConnectCli.shellQuote(deviceId) + " " + option);

    }

    function ping() {
        call("--ping");
    }

    function ring() {
        call("--ring");
    }

    function sendFiles(urls) {
        urls.forEach((url) => call("--share " + KdeConnectCli.shellQuote(String(url))));
    }

    function sendText(text) {
        call("--share-text " + KdeConnectCli.shellQuote(text));
    }

    function sendClipboard() {
        call("--send-clipboard");
    }

    function openFiles() {
    }

    function run(key) {
    }
}
