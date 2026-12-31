import QtQuick

// Runs shell commands and hands each answer to whoever asked for it. Without the part of Plasma
// that can do that, there are no answers, and nothing else happens.
Item {
    id: commands

    property var waiting: ({})

    function run(command, callback) {
        if (shell.ready && !shell.item)
            return ;

        const callbacks = waiting[command] || [];
        if (callback)
            callbacks.push(callback);
        waiting[command] = callbacks;
        shell.item?.start(command);
    }

    Optional {
        id: shell

        backend: "Shell"
        // Somebody may have asked before it was there.
        onReadyChanged: {
            if (item)
                Object.keys(commands.waiting).forEach((command) => item.start(command));
            else
                commands.waiting = {};
        }
    }

    Connections {
        function onAnswered(command, text) {
            const callbacks = commands.waiting[command] || [];
            delete commands.waiting[command];
            callbacks.forEach((callback) => callback(text));
        }

        target: shell.item
    }
}
