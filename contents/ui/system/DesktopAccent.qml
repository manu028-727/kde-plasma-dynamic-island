import QtQuick
import org.kde.kirigami as Kirigami
import "AccentColor.js" as AccentColor

// The accent colour of the desktop, as set in the system's colour settings: the colour of what is
// selected. Qt doesn't notice when only the accent changes, and Kirigami has the colours of the
// Plasma theme here, which may be others. So it is read from the settings, whenever one of the
// two says that something has changed.
Item {
    id: desktop

    required property Commands commands
    // Off while nobody wants it.
    property bool watched: true
    // Until it has been read, and if it can't be.
    property color color: palette.highlight
    readonly property color seen: Kirigami.Theme.highlightColor

    function read() {
        if (watched)
            commands.run("kreadconfig6 --file kdeglobals --group Colors:Selection --key BackgroundNormal", (text) => {
            const found = AccentColor.parse(text);
            color = found ? Qt.rgba(found.r, found.g, found.b, 1) : Qt.binding(() => palette.highlight);
        });

    }

    visible: false
    onWatchedChanged: read()
    onSeenChanged: soon.restart()
    Component.onCompleted: read()

    SystemPalette {
        id: palette

        property color seen: highlight

        colorGroup: SystemPalette.Active
        onSeenChanged: soon.restart()
    }

    // Once everything is written.
    Timer {
        id: soon

        interval: 300
        onTriggered: desktop.read()
    }
}
