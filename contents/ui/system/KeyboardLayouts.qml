import QtQuick
import org.kde.plasma.workspace.keyboardlayout as KeyboardLayout

// The current keyboard layout, and a short announcement when it changes.
Item {
    id: layouts

    property bool announcesChanges: true
    property int announcementMs: 3000
    property bool announcing: false

    readonly property var current: layout.layoutsList[layout.layout] ?? null
    readonly property string shortName: current?.shortName ?? ""
    readonly property string displayName: current?.displayName || shortName
    readonly property string longName: current?.longName || displayName

    signal announced()

    function stop() {
        timer.stop();
        announcing = false;
    }

    KeyboardLayout.KeyboardLayout {
        id: layout

        // The first change is just the current layout being read.
        property bool ready: false

        Component.onCompleted: Qt.callLater(() => ready = true)
        onLayoutChanged: {
            if (!ready || !layouts.announcesChanges)
                return ;

            layouts.announcing = true;
            timer.restart();
            layouts.announced();
        }
    }

    Timer {
        id: timer

        interval: layouts.announcementMs
        onTriggered: layouts.announcing = false
    }
}
