import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support

// Plasma's old way to run a command. The only one there is for QML.
QtObject {
    id: shell

    signal answered(string command, string text)

    function start(command) {
        source.connectSource(command);
    }

    readonly property Plasma5Support.DataSource source: Plasma5Support.DataSource {
        engine: "executable"
        onNewData: (command, data) => {
            // Before answering, so that the same command can be run again right away.
            disconnectSource(command);
            shell.answered(command, String(data["stdout"] || ""));
        }
    }
}
