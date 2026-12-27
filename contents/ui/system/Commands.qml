import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support

// Runs shell commands and hands each answer to whoever asked for it.
Item {
    id: commands

    property var waiting: ({})

    function run(command, callback) {
        const callbacks = waiting[command] || [];
        if (callback)
            callbacks.push(callback);
        waiting[command] = callbacks;
        source.connectSource(command);
    }

    Plasma5Support.DataSource {
        id: source

        engine: "executable"
        onNewData: (command, data) => {
            const callbacks = commands.waiting[command] || [];
            delete commands.waiting[command];
            // Before answering, so that the same command can be run again right away.
            disconnectSource(command);
            callbacks.forEach((callback) => callback(String(data["stdout"] || "")));
        }
    }
}
